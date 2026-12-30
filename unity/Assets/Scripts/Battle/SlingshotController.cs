using System.Collections;
using UnityEngine;
using SnowDuck.World;

namespace SnowDuck.Battle
{
    // Pull-back aiming: drag to set power and angle, dotted trajectory
    // preview, release to fire. Impact breaks wall blocks with physics.
    public class SlingshotController : MonoBehaviour
    {
        public Transform LaunchPoint;
        public Castle TargetCastle;
        public float MaxPower = 16f;
        public int SnowballsLeft = 10;

        LineRenderer _trajectory;
        Vector2 _dragStart;
        bool _dragging;
        GameObject _loadedBall;

        void Awake()
        {
            _trajectory = gameObject.AddComponent<LineRenderer>();
            _trajectory.positionCount = 24;
            _trajectory.startWidth = 0.09f;
            _trajectory.endWidth = 0.03f;
            _trajectory.material = new Material(Shader.Find("Universal Render Pipeline/Particles/Unlit")
                                                ?? Shader.Find("Particles/Standard Unlit"));
            _trajectory.startColor = new Color(1, 1, 1, 0.9f);
            _trajectory.endColor = new Color(1, 1, 1, 0.15f);
            _trajectory.enabled = false;
        }

        void Update()
        {
            if (SnowballsLeft <= 0) return;
            if (Input.GetMouseButtonDown(0))
            {
                _dragging = true;
                _dragStart = Input.mousePosition;
                LoadBall();
            }
            if (_dragging && Input.GetMouseButton(0))
            {
                var velocity = AimVelocity();
                DrawTrajectory(velocity);
                // ball pulls back with the drag, slingshot feel
                if (_loadedBall != null)
                    _loadedBall.transform.position = LaunchPoint.position - velocity.normalized * PullAmount() * 0.09f;
            }
            if (_dragging && Input.GetMouseButtonUp(0))
            {
                _dragging = false;
                _trajectory.enabled = false;
                Fire(AimVelocity());
            }
        }

        float PullAmount()
        {
            var drag = (Vector2)Input.mousePosition - _dragStart;
            return Mathf.Clamp(drag.magnitude / 320f, 0f, 1f);
        }

        Vector3 AimVelocity()
        {
            var drag = (Vector2)Input.mousePosition - _dragStart;
            // pull down-left to shoot up-right, like a slingshot
            float power = PullAmount() * MaxPower;
            float angle = Mathf.Clamp(38f + (-drag.y / 320f) * 34f, 12f, 72f);
            float side = Mathf.Clamp(-drag.x / 320f, -1f, 1f) * 4.5f;
            float rad = angle * Mathf.Deg2Rad;
            return new Vector3(side, Mathf.Sin(rad) * power, Mathf.Cos(rad) * power);
        }

        void DrawTrajectory(Vector3 velocity)
        {
            _trajectory.enabled = true;
            var pos = LaunchPoint.position;
            var vel = velocity;
            for (int i = 0; i < _trajectory.positionCount; i++)
            {
                _trajectory.SetPosition(i, pos);
                vel += Physics.gravity * 0.09f;
                pos += vel * 0.09f;
            }
        }

        void LoadBall()
        {
            if (_loadedBall != null) Destroy(_loadedBall);
            _loadedBall = GameObject.CreatePrimitive(PrimitiveType.Sphere);
            _loadedBall.transform.localScale = Vector3.one * 0.42f;
            _loadedBall.transform.position = LaunchPoint.position;
            _loadedBall.GetComponent<Renderer>().material = Materials.Snow;
            Destroy(_loadedBall.GetComponent<Collider>());
        }

        void Fire(Vector3 velocity)
        {
            if (_loadedBall == null) return;
            SnowballsLeft--;
            SoundBank.Play("throw");
            var ball = _loadedBall;
            _loadedBall = null;
            var rb = ball.AddComponent<Rigidbody>();
            rb.linearVelocity = velocity;
            var col = ball.AddComponent<SphereCollider>();
            col.radius = 0.5f;
            var impact = ball.AddComponent<SnowballImpact>();
            impact.TargetCastle = TargetCastle;
            var trail = ball.AddComponent<TrailRenderer>();
            trail.time = 0.4f;
            trail.startWidth = 0.3f;
            trail.endWidth = 0f;
            trail.material = _trajectory.material;
            Destroy(ball, 6f);
        }
    }

    // On hit: snow explosion, wall shake, nearby ducks may tumble,
    // ice shell cracks first before the duck falls.
    public class SnowballImpact : MonoBehaviour
    {
        public Castle TargetCastle;
        bool _done;

        void OnCollisionEnter(Collision collision)
        {
            if (_done) return;
            _done = true;
            var point = collision.contacts[0].point;
            Effects.SnowBurst(point, 70);
            Effects.Sparkle(point, 26);
            Effects.StarBurst(point, 20);
            StartCoroutine(HitStop());
            if (TargetCastle != null)
            {
                int gained = TargetCastle.RegisterHit(point);
                if (gained > 0)
                {
                    SoundBank.Play(gained >= 10 ? "hit" : "crack");
                    SnowDuck.UI.GameUI.AddScore(gained);
                    SnowDuck.UI.DamageHud.Damage(true, gained, point);
                }
                StartCoroutine(ShakeCastle());
            }
            Destroy(gameObject, 0.05f);
        }

        IEnumerator HitStop()
        {
            Time.timeScale = 0.25f;
            yield return new WaitForSecondsRealtime(0.14f);
            Time.timeScale = 1f;
        }

        IEnumerator ShakeCastle()
        {
            var tr = TargetCastle.transform;
            var basePos = tr.position;
            float t = 0f;
            while (t < 1f)
            {
                t += Time.deltaTime / 0.35f;
                float amp = 0.12f * (1f - t);
                tr.position = basePos + new Vector3(Random.Range(-amp, amp), Random.Range(-amp, amp) * 0.6f, 0);
                yield return null;
            }
            tr.position = basePos;
        }
    }
}
