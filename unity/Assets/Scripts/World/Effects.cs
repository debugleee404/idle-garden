using UnityEngine;

namespace SnowDuck.World
{
    // Code-built particle effects: snow burst, water spray, sparkle, snowfall.
    public static class Effects
    {
        public static void SnowBurst(Vector3 pos, int count) =>
            Burst(pos, count, "#FFFFFF", 2.6f, 0.55f, 0.09f, true);

        public static void Sparkle(Vector3 pos, int count) =>
            Burst(pos, count, "#CFEAFF", 1.4f, 0.8f, 0.05f, false);

        public static void WaterSpray(Vector3 pos)
        {
            var ps = MakeSystem(pos, "#7FC4F2", 0.07f, 0.5f);
            var main = ps.main; main.startSpeed = 3.2f; main.gravityModifier = 0.9f;
            var shape = ps.shape; shape.shapeType = ParticleSystemShapeType.Cone;
            shape.angle = 24f; shape.radius = 0.15f;
            ps.transform.rotation = Quaternion.Euler(115f, 0, 0);
            ps.Emit(60);
            Object.Destroy(ps.gameObject, 1.4f);
        }

        public static void Steam(Vector3 pos)
        {
            var ps = MakeSystem(pos, "#FFFFFF", 0.16f, 1.1f);
            var main = ps.main; main.startSpeed = 0.55f; main.gravityModifier = -0.25f;
            var shape = ps.shape; shape.shapeType = ParticleSystemShapeType.Sphere; shape.radius = 0.3f;
            ps.Emit(3);
            Object.Destroy(ps.gameObject, 1.8f);
        }

        static Material _starMaterial;
        public static void StarBurst(Vector3 pos, int count = 18)
        {
            if (_starMaterial == null)
            {
                int size = 64;
                var tex = new Texture2D(size, size);
                var center = new Vector2(size / 2f, size / 2f);
                for (int y = 0; y < size; y++)
                for (int x = 0; x < size; x++)
                {
                    var d = new Vector2(x, y) - center;
                    float angle = Mathf.Atan2(d.y, d.x);
                    float radius = size * 0.42f * (0.45f + 0.55f * Mathf.Pow(Mathf.Abs(Mathf.Cos(angle * 2.5f)), 0.7f));
                    float a = d.magnitude <= radius ? 1f : 0f;
                    tex.SetPixel(x, y, new Color(1, 1, 1, a));
                }
                tex.Apply();
                var shader = Shader.Find("Universal Render Pipeline/Particles/Unlit")
                             ?? Shader.Find("Particles/Standard Unlit");
                _starMaterial = new Material(shader);
                _starMaterial.mainTexture = tex;
                _starMaterial.SetColor("_BaseColor", new Color(1f, 0.85f, 0.35f));
            }
            var ps = MakeSystem(pos, "#FFD95E", 0.22f, 0.85f);
            ps.GetComponent<ParticleSystemRenderer>().material = _starMaterial;
            var main = ps.main;
            main.startSpeed = 3.4f;
            main.startRotation = new ParticleSystem.MinMaxCurve(0f, 6.28f);
            main.gravityModifier = 0.55f;
            var shape = ps.shape;
            shape.shapeType = ParticleSystemShapeType.Sphere;
            shape.radius = 0.15f;
            var rot = ps.rotationOverLifetime;
            rot.enabled = true;
            rot.z = new ParticleSystem.MinMaxCurve(-4f, 4f);
            ps.Emit(count);
            Object.Destroy(ps.gameObject, 1.6f);
        }

        static void Burst(Vector3 pos, int count, string hex, float speed, float life, float size, bool gravity)
        {
            var ps = MakeSystem(pos, hex, size, life);
            var main = ps.main; main.startSpeed = speed; main.gravityModifier = gravity ? 0.85f : -0.15f;
            var shape = ps.shape; shape.shapeType = ParticleSystemShapeType.Sphere; shape.radius = 0.25f;
            ps.Emit(count);
            Object.Destroy(ps.gameObject, life + 0.6f);
        }

        static ParticleSystem MakeSystem(Vector3 pos, string hex, float size, float life)
        {
            var go = new GameObject("FX");
            go.transform.position = pos;
            var ps = go.AddComponent<ParticleSystem>();
            var main = ps.main;
            main.loop = false;
            main.startLifetime = life;
            main.startSize = size;
            if (ColorUtility.TryParseHtmlString(hex, out var c)) main.startColor = c;
            var emission = ps.emission; emission.enabled = false;
            var renderer = ps.GetComponent<ParticleSystemRenderer>();
            renderer.material = new Material(Shader.Find("Universal Render Pipeline/Particles/Unlit")
                                           ?? Shader.Find("Particles/Standard Unlit"));
            return ps;
        }
    }

    public static class Snowfall
    {
        public static void Create()
        {
            var go = new GameObject("Snowfall");
            go.transform.position = new Vector3(0, 12f, 0);
            var ps = go.AddComponent<ParticleSystem>();
            var main = ps.main;
            main.loop = true;
            main.startLifetime = 7f;
            main.startSpeed = 1.1f;
            main.startSize = 0.07f;
            main.maxParticles = 900;
            main.simulationSpace = ParticleSystemSimulationSpace.World;
            var emission = ps.emission; emission.rateOverTime = 130f;
            var shape = ps.shape;
            shape.shapeType = ParticleSystemShapeType.Box;
            shape.scale = new Vector3(30f, 1f, 18f);
            var vel = ps.velocityOverLifetime;
            vel.enabled = true;
            vel.y = new ParticleSystem.MinMaxCurve(-1.3f, -1.0f);
            vel.x = new ParticleSystem.MinMaxCurve(-0.35f, 0.35f);
            var renderer = ps.GetComponent<ParticleSystemRenderer>();
            renderer.material = new Material(Shader.Find("Universal Render Pipeline/Particles/Unlit")
                                             ?? Shader.Find("Particles/Standard Unlit"));
        }
    }
}
