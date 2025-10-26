// Godot 4.x CanvasItem shader
shader_type canvas_item;
render_mode unshaded;

uniform vec2 center = vec2(0.5, 0.5);          // 画面中心(正規化UV)
uniform float inner_radius : hint_range(0.0,1.0) = 0.30; // この半径までは彩度=1.0
uniform float outer_radius : hint_range(0.0,1.0) = 0.90; // ここから外で彩度→minへ
uniform float min_saturation : hint_range(0.0,1.0) = 0.20; // 外縁部の彩度
uniform float edge_softness = 1.0;             // 1.0で通常、>1で緩やか、<1で急峻

uniform sampler2D SCREEN_TEXTURE:hint_screen_texture,filter_linear_mipmap;

// 明度(輝度)係数：線形色空間向け
const vec3 LUMA = vec3(0.2126, 0.7152, 0.0722);

void fragment() {
    vec2 uv = SCREEN_UV;
    vec4 col = texture(SCREEN_TEXTURE, uv);

    // 画面アスペクト補正込みで距離を計算（円が縦長にならないように）
    vec2 d = uv - center;
    //d.x *= VIEWPORT_SIZE.x / VIEWPORT_SIZE.y; // アスペクト補正
    float dist = length(d);

    // inner〜outerで 0→1 に補間（内側は0, 外側は1）
    float t = smoothstep(inner_radius, outer_radius, dist);

    // エッジの立ち上がりカーブを少し調整（任意）
    t = pow(t, edge_softness);

    // 彩度係数：中心=1.0, 外縁=min_saturation
    float sat = mix(1.0, min_saturation, t);

    // 彩度を適用：グレー(輝度)と元色を補間
    float gray = dot(col.rgb, LUMA);
    vec3 out_rgb = mix(vec3(gray), col.rgb, sat);

    COLOR = vec4(out_rgb, col.a);
}