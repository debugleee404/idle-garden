using UnityEngine;

namespace SnowDuck.World
{
    // Drag with right mouse / two fingers to orbit, wheel or pinch to zoom.
    // Left drag stays free for slingshot aiming.
    public class CameraOrbit : MonoBehaviour
    {
        public Vector3 Target = new Vector3(0, 1.9f, 6f);
        public float Distance = 17f;
        float _yaw = 24f, _pitch = 16f;

        void Start() => Apply();

        void Update()
        {
            bool orbiting = Input.GetMouseButton(1) || Input.touchCount >= 2;
            if (orbiting)
            {
                float dx = Input.GetAxis("Mouse X");
                float dy = Input.GetAxis("Mouse Y");
                if (Input.touchCount >= 2)
                {
                    dx = Input.GetTouch(0).deltaPosition.x * 0.02f;
                    dy = Input.GetTouch(0).deltaPosition.y * 0.02f;
                }
                _yaw += dx * 4.2f;
                _pitch = Mathf.Clamp(_pitch - dy * 3.2f, 4f, 58f);
                Apply();
            }
            float wheel = Input.GetAxis("Mouse ScrollWheel");
            if (Mathf.Abs(wheel) > 0.001f)
            {
                Distance = Mathf.Clamp(Distance - wheel * 6f, 7f, 20f);
                Apply();
            }
        }

        void Apply()
        {
            var rot = Quaternion.Euler(_pitch, _yaw, 0);
            transform.position = Target + rot * new Vector3(0, 0, -Distance);
            transform.LookAt(Target);
        }
    }
}
