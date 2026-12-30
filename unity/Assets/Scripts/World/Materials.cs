using UnityEngine;

namespace SnowDuck.World
{
    // Shared material factory: one snow, one ice, nation colors.
    // Consistent materials are the core of the art guideline.
    public static class Materials
    {
        static Material _snow, _ice, _ground;
        static readonly System.Collections.Generic.Dictionary<string, Material> Cache = new();

        public static Material Snow => _snow ??= Make("#FFFFFF", 0.55f);
        public static Material Ground => _ground ??= Make("#F4F9FF", 0.35f);

        public static Material Ice
        {
            get
            {
                if (_ice != null) return _ice;
                _ice = Make("#BFE6FF", 0.9f);
                _ice.SetFloat("_Surface", 1f); // transparent in URP Lit
                var c = _ice.color; c.a = 0.45f; _ice.color = c;
                _ice.renderQueue = 3000;
                return _ice;
            }
        }

        public static Material Color(string hex, float smoothness = 0.4f)
        {
            if (!Cache.TryGetValue(hex, out var m)) { m = Make(hex, smoothness); Cache[hex] = m; }
            return m;
        }

        static Material Make(string hex, float smoothness)
        {
            var shader = Shader.Find("Universal Render Pipeline/Lit") ?? Shader.Find("Standard");
            var m = new Material(shader);
            if (ColorUtility.TryParseHtmlString(hex, out var c)) { m.color = c; if (m.HasProperty("_BaseColor")) m.SetColor("_BaseColor", c); }
            if (m.HasProperty("_Smoothness")) m.SetFloat("_Smoothness", smoothness);
            if (m.HasProperty("_Glossiness")) m.SetFloat("_Glossiness", smoothness);
            return m;
        }
    }
}
