using System.Collections;
using UnityEngine;
using SnowDuck.Core;

namespace SnowDuck.World
{
    public class Castle : MonoBehaviour
    {
        public NationId Nation;
        public CastleTheme Theme = CastleThemes.All[0];
        readonly System.Collections.Generic.List<(Renderer r, string part)> _themed = new();

        public void RegisterThemed(Renderer r, string part) => _themed.Add((r, part));

        public void ApplyTheme(CastleTheme theme)
        {
            Theme = theme;
            foreach (var (r, part) in _themed)
            {
                if (r == null) continue;
                r.material = part switch
                {
                    "wall" => Materials.Color(theme.Wall, 0.45f),
                    "tower" => Materials.Color(theme.Tower, 0.45f),
                    "ledge" => Materials.Color(theme.Ledge, 0.35f),
                    "roof" => Materials.Color(theme.Roof, 0.55f),
                    _ => r.material,
                };
            }
            Effects.Sparkle(transform.position + UnityEngine.Vector3.up * 3f, 30);
        }
        readonly GameObject[,] _ducks = new GameObject[GameData.CastleCols, GameData.CastleRows];
        readonly int[,] _ice = new int[GameData.CastleCols, GameData.CastleRows];

        public Vector3 SlotPosition(int col, int row) =>
            transform.position + new Vector3(-3.75f + col * 1.5f, 1.15f + row * 1.35f, -0.55f);

        // Duck drops from above, lands with squash and snow burst.
        public IEnumerator StackDuck(MoldId mold, NationId nation, int col, int row)
        {
            var duck = SnowCharacterFactory.Create(mold, nation, 0.92f);
            duck.transform.SetParent(transform, false);
            var target = SlotPosition(col, row);
            var start = target + Vector3.up * 6f;
            duck.transform.position = start;
            _ducks[col, row] = duck;

            float t = 0f;
            while (t < 1f)
            {
                t += Time.deltaTime / 0.55f;
                float e = t * t; // accelerating fall
                duck.transform.position = Vector3.Lerp(start, target, e);
                yield return null;
            }
            duck.transform.position = target;
            Effects.SnowBurst(target + Vector3.down * 0.2f, 26);
            yield return Squash(duck.transform);
        }

        IEnumerator Squash(Transform tr)
        {
            var baseScale = tr.localScale;
            float t = 0f;
            while (t < 1f)
            {
                t += Time.deltaTime / 0.32f;
                float s = Mathf.Sin(t * Mathf.PI);
                tr.localScale = new Vector3(baseScale.x * (1 + 0.16f * s), baseScale.y * (1 - 0.22f * s), baseScale.z * (1 + 0.16f * s));
                yield return null;
            }
            tr.localScale = baseScale;
        }

        // Water droplets, then an ice shell grows around the duck.
        public IEnumerator SprayWater(int col, int row)
        {
            var duck = _ducks[col, row];
            if (duck == null || _ice[col, row] >= GameData.MaxIce) yield break;
            SoundBank.Play("splash");
            Effects.WaterSpray(duck.transform.position + Vector3.up * 0.8f);
            yield return new WaitForSeconds(0.45f);
            _ice[col, row]++;
            var shell = GameObject.CreatePrimitive(PrimitiveType.Sphere);
            shell.name = $"IceShell_{_ice[col, row]}";
            shell.transform.SetParent(duck.transform, false);
            shell.transform.localPosition = new Vector3(0, 0.72f, 0);
            float s = 1.06f + _ice[col, row] * 0.07f;
            shell.transform.localScale = new Vector3(s, s * 1.18f, s);
            shell.GetComponent<Renderer>().material = Materials.Ice;
            Destroy(shell.GetComponent<Collider>());
            Effects.Sparkle(duck.transform.position + Vector3.up * 1f, 14);
        }

        public int IceAt(int col, int row) => _ice[col, row];

        // Returns score gained. Ice shell breaks first; duck falls after.
        public int RegisterHit(Vector3 point)
        {
            float best = float.MaxValue; int bc = -1, br = -1;
            for (int c = 0; c < GameData.CastleCols; c++)
            for (int r = 0; r < GameData.CastleRows; r++)
            {
                if (_ducks[c, r] == null) continue;
                float d = Vector3.Distance(point, _ducks[c, r].transform.position + Vector3.up * 0.7f);
                if (d < best) { best = d; bc = c; br = r; }
            }
            if (bc < 0 || best > 1.6f) return 0;

            var duck = _ducks[bc, br];
            if (_ice[bc, br] > 0)
            {
                _ice[bc, br]--;
                var shell = duck.transform.Find($"IceShell_{_ice[bc, br] + 1}");
                if (shell != null)
                {
                    Effects.SnowBurst(shell.position, 30);
                    Effects.Sparkle(shell.position, 16);
                    Destroy(shell.gameObject);
                }
                return 5; // ice broken
            }
            _ducks[bc, br] = null;
            StartCoroutine(KnockDuck(duck));
            return 10; // duck down
        }

        System.Collections.IEnumerator KnockDuck(GameObject duck)
        {
            var startPos = duck.transform.position;
            var startRot = duck.transform.rotation;
            float t = 0f;
            while (t < 1f)
            {
                t += Time.deltaTime / 0.65f;
                duck.transform.position = startPos + new Vector3(0, -1.2f * t * t + Mathf.Sin(t * Mathf.PI) * 0.35f, 0.8f * t);
                duck.transform.rotation = startRot * Quaternion.Euler(78f * t, 0, 22f * t);
                yield return null;
            }
            Effects.SnowBurst(duck.transform.position + Vector3.up * 0.2f, 22);
        }
        public GameObject DuckAt(int col, int row) => _ducks[col, row];
    }

    public static class CastleBuilder
    {
        public static Castle Build(NationId nation, Vector3 position)
        {
            var root = new GameObject($"Castle_{nation}");
            root.transform.position = position;
            var castle = root.AddComponent<Castle>();
            castle.Nation = nation;

            var theme = castle.Theme;
            var wallMat = Materials.Color(theme.Wall, 0.45f);
            // main wall
            castle.RegisterThemed(Box(root, new Vector3(0, 1.7f, 0.55f), new Vector3(10.4f, 3.4f, 1.1f), wallMat), "wall");
            // battlements
            for (int i = 0; i < 7; i++)
                castle.RegisterThemed(Box(root, new Vector3(-4.8f + i * 1.6f, 3.65f, 0.55f), new Vector3(0.9f, 0.55f, 1.1f), wallMat), "wall");
            // towers
            foreach (var x in new[] { -5.9f, 5.9f })
            {
                var tower = GameObject.CreatePrimitive(PrimitiveType.Cylinder);
                tower.transform.SetParent(root.transform, false);
                tower.transform.localPosition = new Vector3(x, 2.4f, 0.4f);
                tower.transform.localScale = new Vector3(2.2f, 2.4f, 2.2f);
                tower.GetComponent<Renderer>().material = Materials.Color(theme.Tower, 0.45f);
                castle.RegisterThemed(tower.GetComponent<Renderer>(), "tower");
                Object.Destroy(tower.GetComponent<Collider>());
                // nation flag
                var pole = GameObject.CreatePrimitive(PrimitiveType.Cylinder);
                pole.transform.SetParent(root.transform, false);
                pole.transform.localPosition = new Vector3(x, 5.6f, 0.4f);
                pole.transform.localScale = new Vector3(0.07f, 0.9f, 0.07f);
                pole.GetComponent<Renderer>().material = Materials.Color("#8A5A33", 0.4f);
                Object.Destroy(pole.GetComponent<Collider>());
                castle.RegisterThemed(Box(root, new Vector3(x + 0.42f, 6.15f, 0.4f), new Vector3(0.85f, 0.5f, 0.05f),
                    Materials.Color(GameData.Nations[nation].ColorHex, 0.6f)), "roof");
            }
            // ledges ducks stand on
            for (int row = 0; row < GameData.CastleRows; row++)
                castle.RegisterThemed(Box(root, new Vector3(0, 0.98f + row * 1.35f, -0.45f), new Vector3(9.6f, 0.16f, 1.1f),
                    Materials.Color(theme.Ledge, 0.35f)), "ledge");
            return castle;
        }

        static Renderer Box(GameObject parent, Vector3 pos, Vector3 scale, Material mat)
        {
            var go = GameObject.CreatePrimitive(PrimitiveType.Cube);
            go.transform.SetParent(parent.transform, false);
            go.transform.localPosition = pos;
            go.transform.localScale = scale;
            var r = go.GetComponent<Renderer>();
            r.material = mat;
            Object.Destroy(go.GetComponent<Collider>());
            return r;
        }
    }
}
