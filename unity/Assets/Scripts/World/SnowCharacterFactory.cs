using UnityEngine;
using SnowDuck.Core;

namespace SnowDuck.World
{
    // Builds low-poly clay characters from primitives at runtime.
    // No imported models, no AI images: style stays consistent.
    public static class SnowCharacterFactory
    {
        public static GameObject Create(MoldId mold, NationId nation, float scale = 1f)
        {
            var root = new GameObject($"Snow_{mold}");
            root.transform.localScale = Vector3.one * scale;
            var nationColor = GameData.Nations[nation].ColorHex;
            var bodyMat = mold == MoldId.GoldDuck ? Materials.Color("#FFE9A8", 0.7f)
                        : mold == MoldId.Penguin ? Materials.Color("#3A4A63", 0.5f)
                        : mold == MoldId.Bear ? Materials.Color("#F4E9DC", 0.45f)
                        : Materials.Snow;

            // body: two stacked spheres
            Sphere(root, new Vector3(0, 0.42f, 0), new Vector3(0.95f, 0.8f, 0.9f), bodyMat);
            Sphere(root, new Vector3(0, 1.02f, 0), new Vector3(0.72f, 0.68f, 0.68f), bodyMat);
            // belly
            Sphere(root, new Vector3(0, 0.4f, 0.3f), new Vector3(0.6f, 0.62f, 0.42f),
                   mold == MoldId.Penguin ? Materials.Snow : Materials.Color("#E8F1FA", 0.5f));
            // wings
            Sphere(root, new Vector3(-0.5f, 0.55f, 0), new Vector3(0.24f, 0.5f, 0.34f), bodyMat, new Vector3(0, 0, 18));
            Sphere(root, new Vector3(0.5f, 0.55f, 0), new Vector3(0.24f, 0.5f, 0.34f), bodyMat, new Vector3(0, 0, -18));

            // ears per mold
            switch (mold)
            {
                case MoldId.Rabbit:
                    Sphere(root, new Vector3(-0.2f, 1.62f, 0), new Vector3(0.18f, 0.62f, 0.12f), bodyMat);
                    Sphere(root, new Vector3(0.2f, 1.62f, 0), new Vector3(0.18f, 0.62f, 0.12f), bodyMat);
                    break;
                case MoldId.Bear:
                    Sphere(root, new Vector3(-0.3f, 1.34f, 0), Vector3.one * 0.3f, bodyMat);
                    Sphere(root, new Vector3(0.3f, 1.34f, 0), Vector3.one * 0.3f, bodyMat);
                    break;
                case MoldId.Cat:
                    Cone(root, new Vector3(-0.26f, 1.42f, 0), 0.16f, 0.34f, bodyMat);
                    Cone(root, new Vector3(0.26f, 1.42f, 0), 0.16f, 0.34f, bodyMat);
                    break;
            }

            // face
            var eyeMat = Materials.Color("#1B2238", 0.8f);
            Sphere(root, new Vector3(-0.16f, 1.08f, 0.31f), Vector3.one * 0.09f, eyeMat);
            Sphere(root, new Vector3(0.16f, 1.08f, 0.31f), Vector3.one * 0.09f, eyeMat);
            var cheek = Materials.Color("#F6B8C1", 0.4f);
            Sphere(root, new Vector3(-0.3f, 0.96f, 0.28f), new Vector3(0.16f, 0.1f, 0.06f), cheek);
            Sphere(root, new Vector3(0.3f, 0.96f, 0.28f), new Vector3(0.16f, 0.1f, 0.06f), cheek);

            if (mold is MoldId.Duck or MoldId.GoldDuck or MoldId.Penguin)
                Sphere(root, new Vector3(0, 0.96f, 0.36f), new Vector3(0.3f, 0.14f, 0.2f), Materials.Color("#F5A623", 0.5f));
            else if (mold == MoldId.Snowman)
                Cone(root, new Vector3(0, 0.98f, 0.48f), 0.07f, 0.34f, Materials.Color("#E4572E", 0.5f), new Vector3(90, 0, 0));
            else
                Sphere(root, new Vector3(0, 0.98f, 0.34f), new Vector3(0.12f, 0.09f, 0.08f), Materials.Color("#8A5A33", 0.5f));

            // nation scarf
            var scarf = Materials.Color(nationColor, 0.6f);
            var ring = GameObject.CreatePrimitive(PrimitiveType.Cylinder);
            ring.transform.SetParent(root.transform, false);
            ring.transform.localPosition = new Vector3(0, 0.78f, 0);
            ring.transform.localScale = new Vector3(0.78f, 0.09f, 0.78f);
            ring.GetComponent<Renderer>().material = scarf;
            Object.Destroy(ring.GetComponent<Collider>());
            Box(root, new Vector3(0.3f, 0.58f, 0.3f), new Vector3(0.18f, 0.36f, 0.06f), scarf);

            return root;
        }

        static void Sphere(GameObject parent, Vector3 pos, Vector3 scale, Material mat, Vector3 euler = default)
        {
            var go = GameObject.CreatePrimitive(PrimitiveType.Sphere);
            go.transform.SetParent(parent.transform, false);
            go.transform.localPosition = pos;
            go.transform.localScale = scale;
            go.transform.localEulerAngles = euler;
            go.GetComponent<Renderer>().material = mat;
            Object.Destroy(go.GetComponent<Collider>());
        }

        static void Box(GameObject parent, Vector3 pos, Vector3 scale, Material mat)
        {
            var go = GameObject.CreatePrimitive(PrimitiveType.Cube);
            go.transform.SetParent(parent.transform, false);
            go.transform.localPosition = pos;
            go.transform.localScale = scale;
            go.GetComponent<Renderer>().material = mat;
            Object.Destroy(go.GetComponent<Collider>());
        }

        static void Cone(GameObject parent, Vector3 pos, float radius, float height, Material mat, Vector3 euler = default)
        {
            // Unity has no cone primitive; use a stretched sphere tip approximation via cylinder taper fallback.
            var go = GameObject.CreatePrimitive(PrimitiveType.Cylinder);
            go.transform.SetParent(parent.transform, false);
            go.transform.localPosition = pos;
            go.transform.localScale = new Vector3(radius * 2, height / 2, radius * 2);
            go.transform.localEulerAngles = euler;
            go.GetComponent<Renderer>().material = mat;
            Object.Destroy(go.GetComponent<Collider>());
        }
    }
}
