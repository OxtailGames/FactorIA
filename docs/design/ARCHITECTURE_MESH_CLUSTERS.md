# FactorIA Architecture: mesh clusters

A part of [ARCHITECTURE.md](ARCHITECTURE.md). The user's page is
[docs/assets/ASSETS_MESH_CLUSTERS.md](../assets/ASSETS_MESH_CLUSTERS.md).

A dense static mesh becomes a hierarchy of small triangle clusters, written to a file of fixed-size pages. This is CPU
work only: nothing in `engine/render` reads it. The code is in `engine/scene`:

| File | What it holds |
|---|---|
| `mesh_clusters.h` | The hierarchy in memory, the builder, the quantisation and `choose_clusters`. |
| `mesh_cluster_file.h` | The `.fclu` file: writer, checked reader, `decode_cluster`. |
| `mesh_cluster_model.h` | A glTF model's clusters: who can have them, the builder's input and the project cache. |

`tools/common` reports them (`assets_clusters.h`: `assets.import`, `model.check`) and packs them (`export_clusters.cpp`).

## The builder

`build(source)` takes positions, normals, optional tangents, two texture coordinates and colours, and triangles split
into parts (one per material).

1. Every vertex goes onto one grid for the whole mesh. Equal vertices merge; triangles with two corners on one grid point
   are dropped. A position on an edge that one triangle uses, or that does not pair up, is on the source's boundary.
2. Each part is cut into clusters of at most 128 triangles and 128 vertices. A cluster never holds two materials.
3. A level: neighbouring clusters are grouped (16 aimed at, 24 at most), positions that two groups share are locked, and
   each group is simplified to half its triangles on its own, then cut into clusters again. The result is kept when it has
   at most 85 % of the triangles, every triangle is of one material, and its edges match the group's: an edge may only
   differ along the source's own boundary, away from what another group shares. A second attempt allows collapses across
   seams, with material borders and texture seams protected. A group that fails waits and is grouped with other
   neighbours at the next level (`refusedGroups` counts the attempts the edge test rejected).
4. This repeats until one cluster is left or no group got smaller. What has no parent is a root.

The clusters of a level are clustered and simplified as jobs; results are taken in order, so the thread count does not
show in them.

## Invariants

- **Closed cuts.** Any cut `choose_clusters` returns has no open edge that the source did not have: group borders are
  locked, and a simplification that would change the group's edges is refused.
- **Monotone error and spheres.** A group's `error` is at least that of every group below it plus what its own step
  added, and its sphere encloses theirs. So "the error on screen is small enough" is monotone along every path, and
  `cluster.group small enough and cluster.parent not` picks each piece of surface exactly once, with no traversal.
- **The stated error covers the distance.** A step's error is the larger of the simplifier's own and the distance
  measured both ways between the group before and after (vertices, edge middles and triangle centres). The test allows
  10 % and one grid step over the stated value, since the distance is sampled.
- **Shared grid.** Positions are integers on one grid with a power-of-two step, so two clusters that share a vertex
  decode it to the same bits.
- **Same bytes everywhere.** The same input gives the same file on any number of threads and on any platform (the build
  turns floating-point contraction off; a stored hash in the tests catches a difference).

A cut is chosen for a `View` (eye in the mesh's space, pixels per unit at distance 1, near distance): a group is small
enough when `error * pixelsPerUnit <= pixelError * max(distance to its sphere, near)`.

The triangle codec keeps the order and the winding of triangles but may rotate the corners of one; nothing may depend on
which corner comes first.

## The file

Little-endian. Version `kFileVersion` (1).

| Part | Content |
|---|---|
| Header, 160 bytes | `FCLU`, version, header plus table bytes, page size, attribute flags, counts (parts, groups, clusters, pages, resident pages, levels, page links), source and coarsest triangles, grid (origin, position step, uv step), bounds, bytes of the names, key (32 bytes), hash of the tables, hash of the header before this field. |
| Tables | Parts (material, flags, triangles, name), groups (sphere, error, level), clusters (part, group, parent, page, slot, triangle and vertex counts, normal cone, sphere), page directory (bytes, clusters, hash, links), the links. |
| Pages, from the next multiple of 16 | 128 KB each; only the last may be shorter. |

A page starts with `FCPG`, its number, its cluster count and its size, then one offset per cluster and the cluster
blocks. A block is a 36-byte header (cluster, counts, the texture coordinate bases and shifts, stream sizes) and two
compressed streams: the vertices (meshoptimizer's vertex codec) and the triangles (its meshlet codec). A vertex is, in
32-bit words: position x, y, z, the octahedral normal, then as the flags say the tangent, uv0, uv1 and the colour.

Packing: the clusters that one group replaces are in one page, so that they can be swapped for their parents at once.
Roots come first (in groups of at most 16), so the first `residentPages` pages hold everything a far view needs and can
stay loaded. Then coarser levels before finer ones, each in Morton order of its place, first fit among the last four open
pages. Each page's directory entry lists the pages that hold the clusters replacing its own (`parents`) and the ones its
clusters replace (`children`). A page decodes with the tables and its own bytes, nothing else.

**Page size.** 128 KB holds about 8,700 triangles. A group of 24 clusters with every attribute and incompressible data
takes about 110 KB, so a smaller page could not promise to hold a whole group.

## The reader

`read_cluster_info` reads the header, then the tables, and `read_cluster_page` one page, all through a
`(offset, size)` reader: `fs::read_range`, a package entry or memory. Every count is checked against the file's size
before anything is allocated (tables are at most 256 MB), then every index, range and number, and the three hashes. A
damaged file gives a message that names it; it never gives a crash. The fuzz target is `tools/fuzz/targets/clusters.cpp`.

## The model's file and its cache

`cluster_model` puts every node's mesh of a glTF model into one source (nodes' transforms applied, mirrored nodes
rewound, one part per material). What cannot be a still opaque mesh is refused from the JSON alone, before a buffer is
loaded. The cache is `.factoria/cache/clusters/<hash of the model's path>.fclu`; its key is the SHA-256 of the file
format, builder and page size numbers and of every byte of the model and its external buffers. A hit reads the file and
checks every page. The builder runs on the calling thread and the job workers, and stops when the command is cancelled.

An export packs the file as `<model>.fclu`, cut from the project's model: the mesh step (quantisation) changes the model
that ships, not its clusters, so a shipped model's bytes do not give the file's key.

## Limits and measures

| Limit | Value |
|---|---|
| Triangles of one model | 8,000,000, and the project's `importLimits` |
| Triangles and vertices of a cluster | 128 |
| Clusters of a group | 24 |
| Coordinates | within 10,000 km |

A closed mesh of 1,000,000 triangles, Release, Apple M5: built in 2.2 s, 400 MB at the peak, 15,943 clusters in 15
levels, one root of 98 triangles, 14.8 bytes per source triangle, 108 pages; one page decodes on one thread in 0.25 ms
at the median and 0.3 ms at worst. `FA_CLUSTER_MEASURE=1000` with the cases `mesh clusters: measure` and
`mesh cluster file: measure` of `fa_test_scene` prints these.

## Not done

Nothing draws the clusters, nothing streams the pages at run time, and there is no displacement. Skinned and morphed
meshes are not clustered. Collision and ray tracing geometry are the model's own.
