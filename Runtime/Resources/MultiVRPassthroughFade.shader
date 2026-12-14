// 全螢幕把虛擬畫面變淡，讓底下的 Meta 透視層（v209 起固定為 Underlay）透出來。
// 結果 = 虛擬畫面 × (1-_Opacity) + 現實畫面 × _Opacity（合成器依畫面 alpha 混合 Underlay）
Shader "Hidden/MultiVR/PassthroughFade"
{
    Properties
    {
        _Opacity ("Opacity", Range(0, 1)) = 0
    }
    SubShader
    {
        Tags { "Queue" = "Overlay+1000" "RenderType" = "Transparent" "IgnoreProjector" = "True" }
        Pass
        {
            ZTest Always
            ZWrite Off
            Cull Off
            // 目標顏色與 alpha 都乘上 (1-_Opacity)
            Blend Zero OneMinusSrcAlpha

            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_instancing
            #include "UnityCG.cginc"

            float _Opacity;

            struct appdata
            {
                float4 vertex : POSITION;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            struct v2f
            {
                float4 pos : SV_POSITION;
                UNITY_VERTEX_OUTPUT_STEREO
            };

            v2f vert(appdata v)
            {
                v2f o;
                UNITY_SETUP_INSTANCE_ID(v);
                UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);
                // Unity Quad 頂點是 ±0.5 → 直接鋪滿裁切空間（兩眼都整片覆蓋，不看相機矩陣）
                o.pos = float4(v.vertex.xy * 2.0, UNITY_NEAR_CLIP_VALUE, 1.0);
                return o;
            }

            fixed4 frag(v2f i) : SV_Target
            {
                return fixed4(0, 0, 0, _Opacity);
            }
            ENDCG
        }
    }
}
