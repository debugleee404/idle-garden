using System.Collections;
using UnityEngine;
using SnowDuck.Core;

namespace SnowDuck.World
{
    // Mold crafting station: snow fills the mold, press stamps down,
    // steam rises while it sets, duck pops out with a burst.
    public class CraftStation : MonoBehaviour
    {
        GameObject _press;
        GameObject _snowFill;
        Vector3 _pressHome;

        public static CraftStation Build(Vector3 position)
        {
            var root = new GameObject("CraftStation");
            root.transform.position = position;
            var station = root.AddComponent<CraftStation>();

            // table
            Box(root, new Vector3(0, 0.55f, 0), new Vector3(2.6f, 0.18f, 1.8f), Materials.Color("#C4A075", 0.45f));
            foreach (var x in new[] { -1.1f, 1.1f })
                Box(root, new Vector3(x, 0.25f, 0), new Vector3(0.18f, 0.55f, 1.4f), Materials.Color("#A9744F", 0.45f));
            // mold base: duck-shaped cavity hinted by a rim
            var rim = GameObject.CreatePrimitive(PrimitiveType.Cylinder);
            rim.transform.SetParent(root.transform, false);
            rim.transform.localPosition = new Vector3(0, 0.72f, 0);
            rim.transform.localScale = new Vector3(1.15f, 0.14f, 1.15f);
            rim.GetComponent<Renderer>().material = Materials.Color("#5B7DB1", 0.6f);
            Destroy(rim.GetComponent<Collider>());

            // press arm
            Box(root, new Vector3(-1.35f, 1.5f, 0), new Vector3(0.16f, 1.9f, 0.16f), Materials.Color("#8A5A33", 0.45f));
            station._press = Box(root, new Vector3(0, 2.15f, 0), new Vector3(1.25f, 0.22f, 1.25f),
                Materials.Color("#5B7DB1", 0.6f)).gameObject;
            station._pressHome = station._press.transform.localPosition;

            // snow fill starts hidden, grows during crafting
            station._snowFill = GameObject.CreatePrimitive(PrimitiveType.Sphere);
            station._snowFill.transform.SetParent(root.transform, false);
            station._snowFill.transform.localPosition = new Vector3(0, 0.82f, 0);
            station._snowFill.transform.localScale = Vector3.zero;
            station._snowFill.GetComponent<Renderer>().material = Materials.Snow;
            Destroy(station._snowFill.GetComponent<Collider>());
            return station;
        }

        public IEnumerator Craft(MoldId mold, NationId nation, float seconds, System.Action<GameObject> onDone)
        {
            // 1. snow fills the mold
            float t = 0f;
            while (t < 1f)
            {
                t += Time.deltaTime / 0.7f;
                float s = Mathf.SmoothStep(0f, 1f, t);
                _snowFill.transform.localScale = new Vector3(0.95f * s, 0.62f * s, 0.95f * s);
                yield return null;
            }
            Effects.SnowBurst(transform.position + Vector3.up * 1f, 16);

            // 2. press stamps down with squash
            yield return MovePress(_pressHome + Vector3.down * 1.18f, 0.32f, easeIn: true);
            Effects.SnowBurst(transform.position + Vector3.up * 0.85f, 24);
            SoundBank.Play("stamp");
            yield return new WaitForSeconds(0.18f);
            yield return MovePress(_pressHome, 0.45f, easeIn: false);

            // 3. setting: steam rises, mold glows faintly
            float setTime = Mathf.Max(0.8f, seconds);
            float elapsed = 0f;
            while (elapsed < setTime)
            {
                elapsed += Time.deltaTime;
                if (Random.value < 0.35f)
                    Effects.Steam(transform.position + Vector3.up * 1.05f);
                float pulse = 1f + Mathf.Sin(elapsed * 6f) * 0.02f;
                _snowFill.transform.localScale = new Vector3(0.95f * pulse, 0.62f, 0.95f * pulse);
                yield return null;
            }

            // 4. pop out: duck launches up, spins, lands beside the table
            _snowFill.transform.localScale = Vector3.zero;
            var duck = SnowCharacterFactory.Create(mold, nation, 0.92f);
            var start = transform.position + Vector3.up * 0.9f;
            var land = transform.position + new Vector3(1.9f, 0f, 0.4f);
            duck.transform.position = start;
            Effects.SnowBurst(start, 36);
            Effects.Sparkle(start + Vector3.up * 0.4f, 18);
            SoundBank.Play("pop");
            Effects.StarBurst(start + Vector3.up * 0.5f, 16);

            t = 0f;
            while (t < 1f)
            {
                t += Time.deltaTime / 0.75f;
                var pos = Vector3.Lerp(start, land, t);
                pos.y += Mathf.Sin(t * Mathf.PI) * 1.7f;
                duck.transform.position = pos;
                duck.transform.rotation = Quaternion.Euler(0, 360f * t, 0);
                yield return null;
            }
            duck.transform.position = land;
            duck.transform.rotation = Quaternion.identity;
            Effects.SnowBurst(land + Vector3.up * 0.15f, 20);
            onDone?.Invoke(duck);
        }

        IEnumerator MovePress(Vector3 target, float duration, bool easeIn)
        {
            var start = _press.transform.localPosition;
            float t = 0f;
            while (t < 1f)
            {
                t += Time.deltaTime / duration;
                float e = easeIn ? t * t : 1f - (1f - t) * (1f - t);
                _press.transform.localPosition = Vector3.Lerp(start, target, e);
                yield return null;
            }
            _press.transform.localPosition = target;
        }

        static Renderer Box(GameObject parent, Vector3 pos, Vector3 scale, Material mat)
        {
            var go = GameObject.CreatePrimitive(PrimitiveType.Cube);
            go.transform.SetParent(parent.transform, false);
            go.transform.localPosition = pos;
            go.transform.localScale = scale;
            var r = go.GetComponent<Renderer>();
            r.material = mat;
            Destroy(go.GetComponent<Collider>());
            return r;
        }
    }
}
