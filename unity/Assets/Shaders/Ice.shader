Shader "SnowDuck/Ice"
{
    Properties
    {
        _BaseColor ("Base Color", Color) = (0.75,0.9,1,0.4)
        _RimColor ("Rim Color", Color) = (0.9,0.98,1,1)
        _RimPower ("Rim Power", Range(0.5,6)) = 2.0
    }
    SubShader
    {
        Tags { "RenderType"="Transparent" "Queue"="Transparent" "RenderPipeline"="UniversalPipeline" }
        Pass
        {
            Name "ForwardLit"
            Tags { "LightMode"="UniversalForward" }
            Blend SrcAlpha OneMinusSrcAlpha
            ZWrite Off
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            struct Attributes { float4 positionOS : POSITION; float3 normalOS : NORMAL; };
            struct Varyings {
                float4 positionCS : SV_POSITION;
                float3 positionWS : TEXCOORD0;
                float3 normalWS : TEXCOORD1;
            };
            CBUFFER_START(UnityPerMaterial)
                float4 _BaseColor; float4 _RimColor; float _RimPower;
            CBUFFER_END
            Varyings vert(Attributes IN)
            {
                Varyings OUT;
                OUT.positionWS = TransformObjectToWorld(IN.positionOS.xyz);
                OUT.normalWS = TransformObjectToWorldNormal(IN.normalOS);
                OUT.positionCS = TransformWorldToHClip(OUT.positionWS);
                return OUT;
            }
            half4 frag(Varyings IN) : SV_Target
            {
                float3 N = normalize(IN.normalWS);
                float3 V = normalize(GetWorldSpaceViewDir(IN.positionWS));
                float fresnel = pow(1.0 - saturate(dot(N, V)), _RimPower);
                Light mainLight = GetMainLight();
                float spec = pow(saturate(dot(reflect(-mainLight.direction, N), V)), 64.0);
                float3 col = _BaseColor.rgb + _RimColor.rgb * fresnel * 0.9 + spec * 0.8;
                float alpha = saturate(_BaseColor.a + fresnel * 0.55 + spec * 0.4);
                return half4(col, alpha);
            }
            ENDHLSL
        }
    }
}
