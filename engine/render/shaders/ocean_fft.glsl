// shdc-slang: glsl430:metal_macos:metal_ios:metal_sim:hlsl5:spirv_vk
// The ocean's FFT detail tile (M109 W4b, engine/render/src/ocean_fft.h has the maths and is the CPU twin of this file; the numbers below equal
// its constants, a test keeps them equal). Two compute passes, one workgroup of 128 threads per line of the tile:
//   rows: one workgroup per row j of the spectrum. It builds the four packed spectra of the 256 modes of the row at the clock of the water
//         (h0 from the JONSWAP spectrum and a hash of the mode's index, the dispersion rounded to whole turns of the clock's period), does
//         the inverse transform along the row in shared memory and writes the result to a storage buffer, laid out [field][x][j].
//   cols: one workgroup per column x. It reads that buffer, does the inverse transform along j and writes the four floats of the two
//         halves of the tile image (N wide, 2 N tall, rgba16f): rows 0 .. N-1 = (height, displacement x, displacement z, jacobian xz),
//         rows N .. 2N-1 = (slope x, slope z, jacobian xx, jacobian zz), all times the scale of the uniform.
// A pair of real fields shares one complex transform (a = field one, b = field two: both spectra are Hermitian, so the real part of the
// result is a and the imaginary part is b). No GLES3 / WebGL2 version exists (compute shaders): the compile script gives this file its own
// dialect list, so the web and Android players do not carry it.
@module ocean_fft

@block offt_common
const float OFFT_PI = 3.14159265358979;
const float OFFT_G = 9.81;
const float OFFT_PERIOD = 3600.0;
const float OFFT_LONG_END = 1.0;
const float OFFT_LONG_FULL = 0.6;
const float OFFT_SHORT_FULL = 0.4;
const float OFFT_SHORT_END = 0.25;
const uint OFFT_SEED = 0x0F7A5EEDu;

uint offt_hash(uint x) {
    x ^= x >> 16;
    x *= 0x7feb352du;
    x ^= x >> 15;
    x *= 0x846ca68bu;
    x ^= x >> 16;
    return x;
}

float offt_smooth(float e0, float e1, float x) {
    float t = clamp((x - e0) / (e1 - e0), 0.0, 1.0);
    return t * t * (3.0 - 2.0 * t);
}

vec2 offt_cmul(vec2 a, vec2 b) { return vec2(a.x * b.x - a.y * b.y, a.x * b.y + a.y * b.x); }
vec2 offt_cconj(vec2 a) { return vec2(a.x, -a.y); }
vec2 offt_ci(vec2 a) { return vec2(-a.y, a.x); }  // i * a

// The JONSWAP spectrum of the water (alpha, peak, gamma in offt_s), the same formula as the scene module's.
float offt_density(float w) {
    float w2 = w * w;
    float ratio = offt_s.y / w;
    float r2 = ratio * ratio;
    float base = offt_s.x * OFFT_G * OFFT_G / (w2 * w2 * w) * exp(-1.25 * r2 * r2);
    float sigma = w <= offt_s.y ? 0.07 : 0.09;
    float d = (w - offt_s.y) / (sigma * offt_s.y);
    return base * pow(offt_s.z, exp(-0.5 * d * d));
}

vec2 offt_gauss(int i, int j) {
    uint key = uint(i) | (uint(j) << 12);
    uint a = offt_hash(key ^ offt_hash(OFFT_SEED));
    uint b = offt_hash(a ^ 0x68bc21ebu);
    float u1 = (float(a >> 8) + 0.5) / 16777216.0;
    float u2 = float(b >> 8) / 16777216.0;
    float r = sqrt(-2.0 * log(u1));
    float ang = 2.0 * OFFT_PI * u2;
    return r * vec2(cos(ang), sin(ang));
}

int offt_freq(int i, int n) { return i < n / 2 ? i : i - n; }

// h0 of the mode (i, j) of a tile of n texels a side.
vec2 offt_h0(int i, int j, int n) {
    float dk = 2.0 * OFFT_PI / offt_a.y;
    float kx = dk * float(offt_freq(i, n));
    float kz = dk * float(offt_freq(j, n));
    float kl = sqrt(kx * kx + kz * kz);
    if (kl <= 0.0) return vec2(0.0);
    float band = offt_smooth(OFFT_LONG_END, OFFT_LONG_FULL, 2.0 * OFFT_PI / kl) *
                 offt_smooth(OFFT_SHORT_END, OFFT_SHORT_FULL, 2.0 * OFFT_PI / kl);
    if (band <= 0.0) return vec2(0.0);
    float cosT = (kx * cos(offt_s.w) + kz * sin(offt_s.w)) / kl;
    if (cosT <= 0.0) return vec2(0.0);
    float omega = sqrt(OFFT_G * kl);
    float s2 = offt_density(omega) * (2.0 / OFFT_PI) * cosT * cosT * (OFFT_G / (2.0 * omega)) / kl;
    return 0.5 * sqrt(max(s2, 0.0)) * dk * band * offt_gauss(i, j);
}

// The four packed spectra of the mode (i, j) at the clock offt_a.z (the wrapped time over the period).
void offt_packed(int i, int j, int n, out vec2 c0, out vec2 c1, out vec2 c2, out vec2 c3) {
    float dk = 2.0 * OFFT_PI / offt_a.y;
    float kx = dk * float(offt_freq(i, n));
    float kz = dk * float(offt_freq(j, n));
    float kl = sqrt(kx * kx + kz * kz);
    c0 = vec2(0.0);
    c1 = vec2(0.0);
    c2 = vec2(0.0);
    c3 = vec2(0.0);
    if (kl <= 0.0) return;
    vec2 a = offt_h0(i, j, n);
    vec2 b = offt_h0((n - i) % n, (n - j) % n, n);
    if (dot(a, a) + dot(b, b) <= 0.0) return;
    // omega rounded to a whole number of turns of the period, the phase is the fractional turn
    float turnsCount = max(1.0, floor(sqrt(OFFT_G * kl) * OFFT_PERIOD / (2.0 * OFFT_PI) + 0.5));
    float turns = turnsCount * offt_a.z;
    float phase = 2.0 * OFFT_PI * (turns - floor(turns));
    vec2 e = vec2(cos(phase), sin(phase));
    vec2 h = offt_cmul(a, offt_cconj(e)) + offt_cmul(offt_cconj(b), e);
    vec2 dx = offt_ci((kx / kl) * h);
    vec2 dz = offt_ci((kz / kl) * h);
    vec2 sx = offt_ci(kx * h);
    vec2 sz = offt_ci(kz * h);
    c0 = h + offt_ci(dx);
    c1 = dz + offt_ci((kx * kz / kl) * h);
    c2 = sx + offt_ci(sz);
    c3 = (kx * kx / kl) * h + offt_ci((kz * kz / kl) * h);
}

int offt_log2(int n) {
    int l = 0;
    while ((1 << l) < n) ++l;
    return l;
}

int offt_bitrev(int i, int bits) {
    int r = 0;
    for (int b = 0; b < bits; ++b) {
        r = (r << 1) | (i & 1);
        i >>= 1;
    }
    return r;
}

// The in-place inverse transform (e^(+i), no 1/n) of the four lines of offt_sh, each of n values at offt_sh[f * 256 + index], already in bit
// reversed order. Every thread of the group calls it (it has barriers).
void offt_transform(int n, int tid) {
    for (int len = 2; len <= n; len <<= 1) {
        int hl = len >> 1;
        for (int b = tid; b < n / 2; b += 128) {
            int grp = b / hl;
            int k = b - grp * hl;
            int ia = grp * len + k;
            int ib = ia + hl;
            float ang = 2.0 * OFFT_PI * float(k) / float(len);
            vec2 w = vec2(cos(ang), sin(ang));
            for (int f = 0; f < 4; ++f) {
                vec2 u = offt_sh[f * 256 + ia];
                vec2 v = offt_cmul(offt_sh[f * 256 + ib], w);
                offt_sh[f * 256 + ia] = u + v;
                offt_sh[f * 256 + ib] = u - v;
            }
        }
        barrier();
    }
}
@end

@cs cs_rows
layout(local_size_x=128, local_size_y=1, local_size_z=1) in;
struct offt_item { vec2 v; };
layout(binding=0) writeonly buffer offt_mid_buf { offt_item data[]; } offt_mid;
layout(binding=0) uniform offt_row_params {
    vec4 offt_a;  // x = n, y = the tile's side in metres, z = the wrapped clock over the period, w = the scale of the tile
    vec4 offt_s;  // x = alpha, y = the peak omega, z = gamma, w = the wind direction (radians)
};
shared vec2 offt_sh[1024];
@include_block offt_common

void main() {
    int n = int(offt_a.x + 0.5);
    int j = int(gl_WorkGroupID.x);
    int tid = int(gl_LocalInvocationID.x);
    int bits = offt_log2(n);
    if (j < n) {
        for (int i = tid; i < n; i += 128) {
            vec2 c0, c1, c2, c3;
            offt_packed(i, j, n, c0, c1, c2, c3);
            int r = offt_bitrev(i, bits);
            offt_sh[r] = c0;
            offt_sh[256 + r] = c1;
            offt_sh[512 + r] = c2;
            offt_sh[768 + r] = c3;
        }
    }
    barrier();
    offt_transform(n, tid);
    if (j < n) {
        for (int x = tid; x < n; x += 128)
            for (int f = 0; f < 4; ++f) offt_mid.data[(f * n + x) * n + j].v = offt_sh[f * 256 + x];
    }
}
@end

@cs cs_cols
layout(local_size_x=128, local_size_y=1, local_size_z=1) in;
struct offt_item { vec2 v; };
layout(binding=0) readonly buffer offt_mid_in_buf { offt_item data[]; } offt_mid_in;
layout(binding=1, rgba16f) uniform writeonly image2D offt_img;
layout(binding=0) uniform offt_col_params {
    vec4 offt_a;  // x = n, w = the scale of the tile (the others are the rows' and unused here)
    vec4 offt_s;
};
shared vec2 offt_sh[1024];
@include_block offt_common

void main() {
    int n = int(offt_a.x + 0.5);
    int x = int(gl_WorkGroupID.x);
    int tid = int(gl_LocalInvocationID.x);
    int bits = offt_log2(n);
    if (x < n) {
        for (int j = tid; j < n; j += 128) {
            int r = offt_bitrev(j, bits);
            for (int f = 0; f < 4; ++f) offt_sh[f * 256 + r] = offt_mid_in.data[(f * n + x) * n + j].v;
        }
    }
    barrier();
    offt_transform(n, tid);
    if (x < n) {
        for (int y = tid; y < n; y += 128) {
            vec2 c0 = offt_sh[y];
            vec2 c1 = offt_sh[256 + y];
            vec2 c2 = offt_sh[512 + y];
            vec2 c3 = offt_sh[768 + y];
            imageStore(offt_img, ivec2(x, y), vec4(c0, c1) * offt_a.w);
            imageStore(offt_img, ivec2(x, n + y), vec4(c2, c3) * offt_a.w);
        }
    }
}
@end

@program rows cs_rows
@program cols cs_cols
