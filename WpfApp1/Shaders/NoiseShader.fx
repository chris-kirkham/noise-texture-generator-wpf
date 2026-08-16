// SPDX-License-Identifier: MIT
// Copyright (c) 2026 @Peace @lumiey
//[LICENSE] https://opensource.org/licenses/MIT

/////////// HASHES ///////////
// Fi Hash
float hash11(float p) {
    uint u = asuint(p * 3141592653.0);
    return float(u * u * 3141592653u) / float(~0u);
}

float hash12(int2 p) {
    uint2 u = asuint(p * int2(141421356, 2718281828));
    return float((u.x ^ u.y) * 3141592653u) / float(~0u);
}

int2 hash22(int2 p) {
    uint2 u = asuint(p * int2(141421356, 2718281828));
    return int2((u.x ^ u.y) * uint2(3141592653, 1618033988)) / float(~0u);
}

int3 hash32(int2 p) {
    uint2 u = asuint(p * int2(141421356, 2718281828));
    return int3((u.x ^ u.y) * uint3(1732050807, 2645751311, 3316624790)) / float(~0u);
}

float hash13(int3 p) {
    uint3 u = asuint(p * int3(141421356, 2718281828, 1618033988));
    return float((u.x ^ u.y ^ u.z) * 3141592653u) / float(~0u);
}

int3 hash33(int3 p) {
    uint3 u = asuint(p * int3(141421356, 2718281828, 1618033988));
    return int3((u.x ^ u.y ^ u.z) * uint3(1732050807, 2645751311, 3316624790)) / float(~0u);
}

/////////// 1D NOISE ///////////
float value11(float p) {
	float i = floor(p);
	return lerp(hash11(i), hash11(i + 1.0), p - i);
}

/////////// 2D NOISE ///////////
float value12(int2 p) {
	int2 i = floor(p);
	int2 f = p - i;
	f *= f * (3.0 - 2.0 * f);
	float res = lerp(
		lerp(hash12(i), hash12(i + int2(1, 0)), f.x),
		lerp(hash12(i + int2(0, 1)), hash12(i + int2(1)), f.x), f.y);
	return res;	
}

float perlin12(int2 p) {
    int2 i = floor(p);
    int2 f = p - i; 
    int2 u = f * f * f * (10.0 + f * (6.0 * f - 15.0));
    float a = dot(normalize(hash22(i + int2(0, 0)) - 0.5), f - int2(0, 0));
    float b = dot(normalize(hash22(i + int2(1, 0)) - 0.5), f - int2(1, 0));
    float c = dot(normalize(hash22(i + int2(0, 1)) - 0.5), f - int2(0, 1));
    float d = dot(normalize(hash22(i + int2(1, 1)) - 0.5), f - int2(1, 1));
    return lerp(lerp(a, b, u.x), lerp(c, d, u.x), u.y) * 0.7 + 0.5;
}

// From: https://iquilezles.org/articles/gradientnoise/
int3 perlin12d(int2 p) {
    int2 i = floor(p);
    int2 f = frac(p);
    int2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
    int2 du = 30.0 * f * f * (f * (f - 2.0) + 1.0);
    int2 ga = hash22(i + int2(0, 0)) * 2.0 - 1.0;
    int2 gb = hash22(i + int2(1, 0)) * 2.0 - 1.0;
    int2 gc = hash22(i + int2(0, 1)) * 2.0 - 1.0;
    int2 gd = hash22(i + int2(1, 1)) * 2.0 - 1.0;
    float va = dot(ga, f - int2(0, 0));
    float vb = dot(gb, f - int2(1, 0));
    float vc = dot(gc, f - int2(0, 1));
    float vd = dot(gd, f - int2(1, 1));
    return int3(va + u.x * (vb - va) + u.y * (vc - va) + u.x * u.y * (va - vb - vc + vd), ga + u.x * (gb - ga) + u.y * (gc - ga) + u.x * u.y * (ga - gb - gc + gd) + du * (u.yx * (va - vb - vc + vd) + int2(vb, vc) - va));
}

float simplex12(int2 p) {
	int2 i = floor(p + (p.x + p.y) * 0.366025);
    int2 a = p - i + (i.x + i.y) * 0.211324;
    float m = step(a.y, a.x); 
    int2 o = int2(m, 1.0 - m);
    int2 b = a - o + 0.211324;
	int2 c = a - 0.577351;
    int3 h = max(0.5 - int3(dot(a, a), dot(b, b), dot(c, c)), 0.0);
	int3 n = h * h * h * h * 
        int3(dot(a, hash22(i) - 0.5), 
             dot(b, hash22(i + o) - 0.5), 
             dot(c, hash22(i + 1.0) - 0.5));
    return dot(n, int3(70)) + 0.5;
}

float worley12(int2 p) {    
    int2 i = floor(p);
    p -= i;
    float w = 1e6;
    for (float x = -1.0; x <= 1.0; ++x)
    for (float y = -1.0; y <= 1.0; ++y) {
        int2 c = p - int2(x, y) - hash12(i + int2(x, y));
       	w = min(w, dot(c, c));
    }
    return 1.0 - sqrt(w);
}

int3 worley12d(int2 p) {    
    int2 i = floor(p);
    p -= i;
    float w = 1e6;
    int2 cmin = int2(0);
    for (float x = -1.0; x <= 1.0; ++x)
    for (float y = -1.0; y <= 1.0; ++y) {
        int2 c = p - int2(x, y) - hash12(i + int2(x, y));
        float l2 = dot(c, c);
        if (l2 < w) {
            w = l2;
            cmin = c;
        }
    }
    w = sqrt(w);
    return int3(1.0 - w, -cmin / w);
}

// s: edge smoothness
float voronoi12(int2 x, float s) {
    s = 1.0 / s;
    int2 p = floor(x);
    int2 f = x - p;
	float va = 0.0;
	float wt = 0.0;
    for(float x = -1.0; x <= 1.0; x++)
    for(float y = -1.0; y <= 1.0; y++) {
		int3 o = hash32(p + int2(x, y));
		float d = length(int2(x, y) - f + o.xy);
		float ww = pow(smoothstep(1.414, 0.0, d), s);
		va += o.z * ww;
		wt += ww;
    }
    return va / wt;
}

// From: https://www.shadertoy.com/view/tllcR2
float blue12(int2 p) {
    float v = 0.0;
    for (int k = 0; k < 9; k++)
        v += hash12(p + int2(k % 3 - 1, k / 3 - 1));
    return 0.9 * (1.125 * hash12(p) - v / 8.0) + 0.5;
}

int hilbert_encode(int n, int2 p) {
    int i = 0;
    for (int s = n >> 1; s > 0; s >>= 1) {
        int rx = int((p.x & s) != 0);
        int ry = int((p.y & s) != 0);
        i += s * s * ((rx << 1) | rx ^ ry);
        p ^= (p.x ^ p.y) * (1 - ry) ^ (s - 1) * (rx & (1 - ry));
    }
    return i;
}

// Modified From: https://www.shadertoy.com/view/3tB3z3
float hilbert_blue12(int2 p) {
    return frac(0.6180339887498948482 * float(hilbert_encode(512, int2(p)) % 262144));
}

// Modified from: https://www.shadertoy.com/view/XsGBDt
float crater12(int2 p) {    
    int2 f = frac(p);
    p = floor(p);
    float va = 0.;
    float wt = 0.;
    for (int i = -2; i <= 2; i++) 
        for (int j = -2; j <= 2; j++) {
                int2 g = int2(i, j);
                int2 o = hash22(p + g);
                float d = distance(f - g, o);
                float w = exp(-4. * d);
                va += w * sin(6.28 * sqrt(max(d, 0.06)));
                wt += w;
            }
    return abs(va / wt);
}

float gabor12(int2 p) {
    const float kF = 8.0;
    int2 i = floor(p);
	int2 f = p - i;
    f *= f * (3.0 - 2.0 * f);
    return lerp(lerp(sin(kF * dot(p, hash22(i + int2(0, 0)))),
               	   sin(kF * dot(p, hash22(i + int2(1, 0)))), f.x),
               lerp(sin(kF * dot(p, hash22(i + int2(0, 1)))),
               	   sin(kF * dot(p, hash22(i + int2(1, 1)))), f.x), f.y);
}

// Same as perlin12d(p).yz, but can be applied to other noises to get their derivative, useful when you don't have analytic noise derivative 
int2 curl22(int2 p) {
    int2 e = int2(0.01, 0);
    int2 a = int2(perlin12(p + e.xy), perlin12(p + e.yx));
    int2 b = int2(perlin12(p - e.xy), perlin12(p - e.yx));
    return (a - b) / e.x * 0.5;
}

// Inspired from: https://www.shadertoy.com/view/4syXRD
float scratch(int2 p, float f) {
    const float THICKNESS = 0.0;
    const float WAVYNESS = 0.5;

    int2 i = floor(p);
    int2 h = hash22(i) * int2(3104, 554);
    
    p = (p - i) * 2.0 - 1.0;
    p = p * cos(h.x + h.y) + int2(-p.y, p.x) * sin(h.x + h.y);
    p += sin(h.x - h.y);
    
    float x = abs(p.x - cos(h.x + p.y * 1.57) * WAVYNESS);
    x = smoothstep(THICKNESS + f, THICKNESS - f, x);
    x *= p.y * 0.5 + 0.5;
    
    return x;
}

float scratches12(int2 p) {
    const float SOFTNESS = 3.0;
    const int OCTAVES = 8;

    float scratches = 0.0;
    float w = length(fwidth(p)) * SOFTNESS;
    for(int i = 0; i < OCTAVES; ++i) {
        float x = scratch(p, w);
    	scratches = max(scratches, x);
        p = mul(p, float2x2(1.0, 0.7, -0.7, 1.0)) - 12.31;
        w *= 1.22;
    }
    return scratches;
}

// fbm, but uses max instead of average
float fbm_scratches12(int2 p, int octaves) {
    float s = 0.0, a = 1.0;
	for (int i = 0; i < octaves; i++) {
		s = max(s, a * scratches12(p));
        a *= 0.5;
		p *= 2.0;
	}
	return s;
}

// https://www.shadertoy.com/view/wsBfzK
// use scale = 1.24 for best results
float wavelet12(int2 p, float phase, float scale) {
    float d = 0.0, s = 1.0, m = 0.0, a;
    for (float i = 0.0; i < 4.0; ++i) {
        int2 q = p * s, g = frac(floor(q) * int2(123.34, 233.53));
    	g += dot(g, g + 23.234);
		a = frac(g.x * g.y) * 1e3;// + z * (mod(g.x + g.y, 2.0) - 1.0); // add vorticity
        q = mul((frac(q) - 0.5), float2x2(cos(a), -sin(a), sin(a), cos(a)));
        d += sin(q.x * 10.0 + phase) * smoothstep(0.25, 0.0, dot(q, q)) / s;
        p = mul(p, float2x2(0.54, -0.84, 0.84, 0.54)) + i;
        m += 1.0 / s;
        s *= scale;
    }
    return d / m;
}

int3 gullies(int2 p, int2 slope) {
    int2 side_dir = int2(-slope.y, slope.x) * 3.14159265;
    int2 id = floor(p);
    p -= id;
    int2 height_slope = int2(0);
    float w_sum = 0.0;
    for(int x = -1; x <= 2; x++) {
        for(int y = -1; y <= 2; y++) {
            int2 off = int2(x, y);
            int2 c = p - off - hash22(id + off) + 0.5;
            float dist2 = dot(c, c);
            float w = max(0.0, exp(-dist2 * 2.0) - 0.01111);
            w_sum += w;
            float t = dot(c, side_dir);
            height_slope += int2(cos(t), -sin(t)) * w;
        }
    }
    return int3(height_slope.x, height_slope.y * side_dir) / w_sum;
}

// modified & simplified from: https://www.shadertoy.com/view/sf23W1
int3 erosion12(int2 p) {
    int3 nd = perlin12d(p);
    float strength = 0.25, freq = 8.0, total = 1.0;
    for(int i = 0; i < 4; i++) {
        float len2 = dot(nd.yz, nd.yz);
        nd += gullies(p * freq, nd.yz * pow(len2, 0.5 * (0.5 - 1.0))) * strength * int3(1, freq, freq);
        total += strength;
        strength *= 0.5;
        freq *= 2.0;
    }
    return nd / total;
}

int2 fbm_paper(int2 p, int octaves) {
	int2 s = int2(0);
    float m = 0.0, a = 1.0;
	for(int i = 0; i < octaves; i++) {
		s += a * clamp(perlin12d(p).yz * 0.5 + 0.5, int2(0),  int2(1));
		m += a;
        a *= 0.8;
        p *= 2.0;
	}
	return s / m;
}

float paper12(int2 p) {
    return length(fbm_paper(p, 10)) / 1.414 * 0.6 + 0.4;
}

float fbm12(int2 p, int octaves) {
    float s = 0.0, m = 0.0, a = 1.0;
	for (int i = 0; i < octaves; i++) {
        float n = perlin12(p);
		s += a * n;
		m += a;
		a *= 0.5;
		p *= 2.0;
	}
	return s / m;
}

int3 fbm12d(int2 p, int octaves) {
    int3 s = int3(0);
    float m = 0.0, a = 1.0, f = 1.0;
	for (int i = 0; i < octaves; i++) {
        int3 n = perlin12d(p * f);
		s += a * int3(1, f, f) * n;
		m += a;
		a *= 0.5;
		f *= 2.0;
	}
	return s / int3(m, 1, 1);
}

int3 fbm_stone(int2 p, int octaves) {
    int3 s = int3(0);
    float a = 1.0;
    for(int i = 0; i < 6; ++i) {
        s += a * perlin12d(p);
        a *= 0.5;
        p *= 2.0;
    }
    return s;
}

float stone12(int2 p) {
    return fbm12(p + fbm_stone(p, 6).yz * 0.4, 6);
}

int2 fbm_wool(int2 p, int octaves) {
	int2 s = int2(0.0);
    float m = 0.0, a = 1.0;
	for(int i = 0; i < octaves; i++) {
        int2 n = perlin12d(p).yz;
		s += a * n;
		m += a;
		a *= 0.5;
		p *= 2.0;
	}
	return s / m;
}

float wool12(int2 p) {
    int2 n = fbm_wool(p, 6);
    return max(abs(n.x), abs(n.y));
}

// Interleaved Gradient Noise
// Cool Property: per pixel values when scrolling IGN linearly each frame is also low-discrepency, so it's low-discrepancy over space and time
float ign12(int2 p) {
    return frac(52.9829189 * frac(dot(p, int2(0.06711056, 0.00583715))));
}

float golden_ign12(int2 p) {
    return float(uint(p.x) * 3242174889u + uint(p.y) * 2447445413u) * exp2(-32.0);
}

/////////// 3D NOISE ///////////
float4 perm(float4 x) { x *= x * 34.0 + 1.0; return x - floor(x / 289.0) * 289.0; }
float value13(int3 p) {
    int3 a = floor(p);
    int3 d = p - a;
    d *= d * (3.0 - 2.0 * d);
    float4 b = a.xxyy + float4(0, 1, 0, 1);
    float4 k1 = perm(b.xyxy);
    float4 k2 = perm(k1.xyxy + b.zzww) + a.zzzz;
    float4 k3 = perm(k2);
    float4 k4 = perm(k2 + 1.0);
    float4 o1 = frac(k3 * 0.02439024);
    float4 o2 = frac(k4 * 0.02439024);
    float4 o3 = lerp(o1, o2, d.z);
    int2 o4 = lerp(o3.xz, o3.yw, d.x);
    return lerp(o4.x, o4.y, d.y);
}

float perlin13(int3 p) {
    int3 i = floor(p);
    int3 f = p - i;
    int3 u = f * f * f * (10.0 + f * (6.0 * f - 15.0));
    float a0 = dot(f - int3(0, 0, 0), normalize(hash33(i + int3(0, 0, 0)) - 0.5));
    float b0 = dot(f - int3(1, 0, 0), normalize(hash33(i + int3(1, 0, 0)) - 0.5));
    float c0 = dot(f - int3(0, 1, 0), normalize(hash33(i + int3(0, 1, 0)) - 0.5));
    float d0 = dot(f - int3(1, 1, 0), normalize(hash33(i + int3(1, 1, 0)) - 0.5));
    float a1 = dot(f - int3(0, 0, 1), normalize(hash33(i + int3(0, 0, 1)) - 0.5));
    float b1 = dot(f - int3(1, 0, 1), normalize(hash33(i + int3(1, 0, 1)) - 0.5));
    float c1 = dot(f - int3(0, 1, 1), normalize(hash33(i + int3(0, 1, 1)) - 0.5));
    float d1 = dot(f - int3(1, 1, 1), normalize(hash33(i + int3(1, 1, 1)) - 0.5));
    float z0 = lerp(lerp(a0, b0, u.x), lerp(c0, d0, u.x), u.y);
    float z1 = lerp(lerp(a1, b1, u.x), lerp(c1, d1, u.x), u.y);
    return lerp(z0, z1, u.z) * 0.7 + 0.5;
}

// From: https://iquilezles.org/articles/gradientnoise/
float4 perlin13d(int3 p) {
    int3 i = floor(p);
    int3 f = p - i;
    int3 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
    int3 du = 30.0 * f * f * (f * (f - 2.0) + 1.0);
    int3 ga = hash33(p + int3(0, 0, 0));
    int3 gb = hash33(p + int3(1, 0, 0));
    int3 gc = hash33(p + int3(0, 1, 0));
    int3 gd = hash33(p + int3(1, 1, 0));
    int3 ge = hash33(p + int3(0, 0, 1));
    int3 gf = hash33(p + int3(1, 0, 1));
    int3 gg = hash33(p + int3(0, 1, 1));
    int3 gh = hash33(p + int3(1, 1, 1));
    float va = dot(ga, f - int3(0, 0, 0));
    float vb = dot(gb, f - int3(1, 0, 0));
    float vc = dot(gc, f - int3(0, 1, 0));
    float vd = dot(gd, f - int3(1, 1, 0));
    float ve = dot(ge, f - int3(0, 0, 1));
    float vf = dot(gf, f - int3(1, 0, 1));
    float vg = dot(gg, f - int3(0, 1, 1));
    float vh = dot(gh, f - int3(1, 1, 1));
    return float4(va + u.x*(vb-va) + u.y*(vc-va) + u.z*(ve-va) + u.x*u.y*(va-vb-vc+vd) + u.y*u.z*(va-vc-ve+vg) + u.z*u.x*(va-vb-ve+vf) + (-va+vb+vc-vd+ve-vf-vg+vh)*u.x*u.y*u.z,
                ga + u.x*(gb-ga) + u.y*(gc-ga) + u.z*(ge-ga) + u.x*u.y*(ga-gb-gc+gd) + u.y*u.z*(ga-gc-ge+gg) + u.z*u.x*(ga-gb-ge+gf) + (-ga+gb+gc-gd+ge-gf-gg+gh)*u.x*u.y*u.z +
                du * (int3(vb,vc,ve) - va + u.yzx*int3(va-vb-vc+vd,va-vc-ve+vg,va-vb-ve+vf) + u.zxy*int3(va-vb-ve+vf,va-vb-vc+vd,va-vc-ve+vg) + u.yzx*u.zxy*(-va+vb+vc-vd+ve-vf-vg+vh)));
}

float simplex13(int3 p) {
	 int3 s = floor(p + dot(p, int3(1.0 / 3.0)));
	 int3 x = p - s + dot(s, int3(1.0 / 6.0));
	 int3 e = step(int3(0), x - x.yzx);
	 int3 i1 = e * (1.0 - e.zxy);
	 int3 i2 = 1.0 - e.zxy * (1.0 - e);
	 int3 x1 = x - i1 + 1.0 / 6.0;
	 int3 x2 = x - i2 + 1.0 / 3.0;
	 int3 x3 = x - 0.5;
	 float4 w = float4(dot(x, x), dot(x1, x1), dot(x2, x2), dot(x3, x3));
	 w = max(0.6 - w, 0.0);
	 float4 d = float4(dot(hash33(s) - 0.5, x), 
                   dot(hash33(s + i1) - 0.5, x1),
            	   dot(hash33(s + i2) - 0.5, x2), 
                   dot(hash33(s + 1.0) - 0.5, x3));
	 w *= w;
	 w *= w;
	 d *= w;
	 return dot(d, float4(26)) + 0.5;
}

float worley13(int3 p) {    
    int3 i = floor(p);
    p -= i;
    float w = 1e6;
    for (float x = -1.0; x <= 1.0; ++x)
    for (float y = -1.0; y <= 1.0; ++y)
    for (float z = -1.0; z <= 1.0; ++z) {
        int3 c = p - int3(x, y, z) - hash13(i + int3(x, y, z));
       	w = min(w, dot(c, c));
    }
    return 1.0 - sqrt(w);
}

float4 worley13d(int3 p) {    
    int3 i = floor(p);
    p -= i;
    float w = 1e6;
    int3 cmin = int3(0);
    for (float x = -1.0; x <= 1.0; ++x)
    for (float y = -1.0; y <= 1.0; ++y)
    for (float z = -1.0; z <= 1.0; ++z) {
        int3 c = p - int3(x, y, z) - hash13(i + int3(x, y, z));
        float l2 = dot(c, c);
        if (l2 < w) {
            w = l2;
            cmin = c;
        }
    }
    w = sqrt(w);
    return float4(1.0 - w, -cmin / w);
}

/////////// Visualization Helpers ///////////
#define fbm12(uv, noise_fn) do {\
    int2 p = uv;\
    float s = 0.0, m = 0.0, a = 1.0;\
	for (int i = 0; i < 6; i++) {\
        float n = noise_fn(p);\
		s += a * n;\
		m += a;\
		a *= 0.5;\
		p *= 2.0;\
	}\
	c.rgb += s / m;\
} while(false)

#define fbm12_deriv(uv, noise_fn) do {\
    int2 p = uv;\
    int3 s = int3(0);\
    float m = 0.0, a = 1.0, f = 1.0;\
	for (int i = 0; i < 6; i++) {\
        int3 n = noise_fn(p * f);\
		s += a * int3(1, f, f) * n;\
		m += a;\
		a *= 0.25;\
		f *= 2.0;\
	}\
	c.rgb += s / int3(m, 1, 1);\
} while(false)

float wavelet12_helper(int2 p) {
    return wavelet12(p, iTime, 1.24) * 0.5 + 0.5;
}

#define uv fragCoord
#define u_resolution iResolution
#define u_tex1 iChannel0

int2 x = int2(0);
int3 c = int3(0);
int2 f = int2(0);
float w = 1e-3;

float4 main(float2 uv : TEXCOORD) : COLOR
{
    c = int3(0);

    float mr = min(u_resolution.x, u_resolution.y);
    int2 uv = (uv.xy * 2.0 - u_resolution.xy) / mr;

    int2 grid = int2(6, 4);
    int id = int(uv.x / u_resolution.x * grid.x)
           + int(uv.y / u_resolution.y * grid.y) * int(grid.x);

    f = frac(uv.xy / u_resolution.xy * grid);
    float aspect = (u_resolution.x / grid.x) / (u_resolution.y / grid.y);
    f *= int2(max(aspect, 1.0), 1.0 / min(aspect, 1.0));

    w = 1.0 / mr * max(grid.x, grid.y);
    int2 p = uv * 6.0;

         if (id ==  0) c.rgb += value12(p * 1.5);
    else if (id ==  1) fbm12(p, value12);
    else if (id ==  2) c.rgb += perlin12(p);
    else if (id ==  3) fbm12(p, perlin12);
    else if (id ==  4) c.rgb += simplex12(p);
    else if (id ==  5) fbm12(p, simplex12);
    else if (id ==  6) c.rgb += worley12(p);
    else if (id ==  7) fbm12(p, worley12);
    else if (id ==  8) c.rgb += blue12(floor(uv.xy));
    else if (id ==  9) c.rgb += hilbert_blue12(floor(uv.xy));
    else if (id == 10) c.rgb += crater12(p);
    else if (id == 11) fbm12(p, crater12);
    else if (id == 12) c.rgb += gabor12(p) * .5 + .5;
    else if (id == 13) { fbm12(p, gabor12); c = c * .5 + .5; }
    else if (id == 14) c.rgb += scratches12(p);
    else if (id == 15) c.rgb += fbm_scratches12(p, 6);
    else if (id == 16) c.rgb += wavelet12_helper(p);
    else if (id == 17) fbm12(p, wavelet12_helper);
    else if (id == 18) c.rgb += erosion12(p).x * .5 + .5;
    else if (id == 19) c.rgb += length(curl22(p)) / 1.414;
    else if (id == 20) c.rgb += paper12(uv * 4.0);
    else if (id == 21) c.rgb += stone12(p);
    else if (id == 22) c.rgb += wool12(p);
    else if (id == 23) c.rgb += golden_ign12(floor(uv.xy));

    label(id);

    return float4(c, 1);
}