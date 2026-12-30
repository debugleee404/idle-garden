using System.Collections;
using UnityEngine;
using SnowDuck.Core;
using SnowDuck.World;

namespace SnowDuck.Battle
{
    // Animated async battle: attackers throw snowballs on arcs,
    // impacts burst, wall shakes, knocked ducks tumble.
    public class BattleDirector : MonoBehaviour
    {
        public IEnumerator PlayBattle(Castle defender, NationId attackerNation, int snowballs, int knocked)
        {
            var attackers = new GameObject[3];
            for (int i = 0; i < attackers.Length; i++)
            {
                attackers[i] = SnowCharacterFactory.Create(MoldId.Duck, attackerNation, 0.95f);
                attackers[i].transform.position = new Vector3(-7.5f + i * 1.7f, 0, -4.5f + (i % 2) * 0.8f);
                attackers[i].transform.LookAt(defender.transform.position + Vector3.up * 1.5f);
            }

            int knockedSoFar = 0;
            for (int i = 0; i < snowballs; i++)
            {
                int col = Random.Range(0, GameData.CastleCols);
                int row = Random.Range(0, 2);
                var target = defender.SlotPosition(col, row) + Vector3.up * 0.8f;
                var from = attackers[i % attackers.Length].transform.position + Vector3.up * 1.3f;
                bool willKnock = knockedSoFar < knocked && defender.DuckAt(col, row) != null;
                StartCoroutine(ThrowBall(from, target, () =>
                {
                    Effects.SnowBurst(target, 30);
                    StartCoroutine(Shake(defender.transform));
                    if (willKnock)
                    {
                        knockedSoFar++;
                        StartCoroutine(KnockDuck(defender.DuckAt(col, row)));
                    }
                }));
                yield return new WaitForSeconds(0.42f);
            }
            yield return new WaitForSeconds(1.2f);
        }

        IEnumerator ThrowBall(Vector3 from, Vector3 to, System.Action onHit)
        {
            var ball = GameObject.CreatePrimitive(PrimitiveType.Sphere);
            ball.transform.localScale = Vector3.one * 0.34f;
            ball.GetComponent<Renderer>().material = Materials.Snow;
            Destroy(ball.GetComponent<Collider>());
            var trail = ball.AddComponent<TrailRenderer>();
            trail.time = 0.35f;
            trail.startWidth = 0.22f;
            trail.endWidth = 0f;
            trail.material = new Material(Shader.Find("Universal Render Pipeline/Particles/Unlit")
                                          ?? Shader.Find("Particles/Standard Unlit"));
            trail.startColor = new Color(1, 1, 1, 0.75f);
            trail.endColor = new Color(1, 1, 1, 0f);

            float t = 0f;
            const float dur = 0.72f;
            while (t < 1f)
            {
                t += Time.deltaTime / dur;
                var pos = Vector3.Lerp(from, to, t);
                pos.y += Mathf.Sin(t * Mathf.PI) * 2.6f; // arc
                ball.transform.position = pos;
                yield return null;
            }
            Destroy(ball);
            onHit?.Invoke();
        }

        IEnumerator Shake(Transform tr)
        {
            var basePos = tr.position;
            float t = 0f;
            while (t < 1f)
            {
                t += Time.deltaTime / 0.28f;
                float amp = 0.09f * (1f - t);
                tr.position = basePos + new Vector3(Random.Range(-amp, amp), Random.Range(-amp, amp) * 0.5f, 0);
                yield return null;
            }
            tr.position = basePos;
        }

        IEnumerator KnockDuck(GameObject duck)
        {
            if (duck == null) yield break;
            var startPos = duck.transform.position;
            var startRot = duck.transform.rotation;
            float t = 0f;
            while (t < 1f)
            {
                t += Time.deltaTime / 0.6f;
                duck.transform.position = startPos + new Vector3(0, -1.1f * t * t, -0.7f * t);
                duck.transform.rotation = startRot * Quaternion.Euler(72f * t, 0, 18f * t);
                yield return null;
            }
        }
    }
}
