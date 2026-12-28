// The Image panel's canvas picture: an RGBA8 picture of any size shown through textures that only ever receive the rectangles
// that changed, at most so many pixels a frame. It draws nothing and knows no document; the painter (or a test) is behind
// PictureStore.
#pragma once

#include <cstddef>
#include <cstdint>
#include <vector>

#include "fa/core/image.h"
#include "fa/tooling/image_paint.h"

namespace fa::editor {

// Which tiles of a picture changed: a rectangle per tile of kImageTile pixels.
inline constexpr int kImageTile = 256;

class ImageTiles {
public:
    void resize(int width, int height);  // nothing marked
    void mark(const ImagePixelRect& rect);
    void mark_all() { mark({0, 0, w_, h_}); }
    void merge(const ImageTiles& other);  // of the same size
    void clear();
    bool any() const { return count_ > 0; }
    // Takes one marked rectangle (each tile once, in turn, so that a tile marked again and again does not starve the others).
    bool take(ImagePixelRect& out);
    int width() const { return w_; }
    int height() const { return h_; }

private:
    int w_ = 0, h_ = 0, cols_ = 0, rows_ = 0;
    std::vector<ImagePixelRect> tiles_;
    std::size_t next_ = 0, count_ = 0;
};

// Where the textures live: the UI painter in the editor, a recorder in a test.
class PictureStore {
public:
    virtual ~PictureStore() = default;
    // A texture of width x height RGBA8 pixels whose contents are not defined yet. 0 when the device refuses it.
    virtual std::uint64_t make(int width, int height) = 0;
    virtual void update(std::uint64_t texture, int x, int y, int width, int height, const std::uint8_t* rgba,
                        int bytesPerRow) = 0;
    virtual void destroy(std::uint64_t texture) = 0;
    // What a picture is drawn with (the texture's view).
    virtual std::uint32_t view(std::uint64_t texture) const = 0;
};

class ImagePicture {
public:
    explicit ImagePicture(PictureStore& store, int maxTexture = 4096);
    ~ImagePicture();
    ImagePicture(const ImagePicture&) = delete;
    ImagePicture& operator=(const ImagePicture&) = delete;

    // The size of the picture. A new size retires the textures and nothing is shown until it is sent again.
    void resize(int width, int height);
    void clear() { resize(0, 0); }
    int width() const { return w_; }
    int height() const { return h_; }
    void mark(const ImagePixelRect& rect) { marked_.mark(rect); }
    void mark_all() { marked_.mark_all(); }
    void mark(const ImageTiles& tiles) { marked_.merge(tiles); }
    // Sends what is marked from `source` (of the picture's size), tile by tile, until `maxPixels` pixels were sent (at least
    // one tile). Returns the pixels sent.
    std::size_t upload(const Image& source, std::size_t maxPixels);
    bool pending() const { return marked_.any(); }
    // The pieces of the textures to draw for the part `visible` of the picture (picture pixels): only tiles already sent.
    struct Piece {
        std::uint32_t view = 0;
        ImagePixelRect rect;  // picture pixels
        float u0 = 0, v0 = 0, u1 = 1, v1 = 1;
    };
    void pieces(const ImagePixelRect& visible, std::vector<Piece>& out) const;
    // The textures retired before the frame that was drawn last can go now.
    void collect();

private:
    PictureStore& store_;
    int maxTexture_ = 4096;
    int w_ = 0, h_ = 0, chunkCols_ = 0;
    std::vector<std::uint64_t> textures_;
    std::vector<std::uint64_t> retired_;
    ImageTiles marked_;
    std::vector<std::uint8_t> sent_;  // one per tile: it has pixels
};

}  // namespace fa::editor
