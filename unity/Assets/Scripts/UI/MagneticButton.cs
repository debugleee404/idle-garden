using UnityEngine;
using UnityEngine.EventSystems;

namespace SnowDuck.UI
{
    // Magnetic button: leans toward the pointer, springs back on exit.
    // Press scale 0.92 with back-out release.
    public class MagneticButton : MonoBehaviour, IPointerEnterHandler, IPointerExitHandler,
        IPointerDownHandler, IPointerUpHandler
    {
        RectTransform _rt;
        Vector2 _home;
        Vector2 _target;
        float _scale = 1f, _scaleTarget = 1f;
        bool _hover;

        void Awake()
        {
            _rt = GetComponent<RectTransform>();
            _home = _rt.anchoredPosition;
            _target = _home;
        }

        void Update()
        {
            if (_hover)
            {
                RectTransformUtility.ScreenPointToLocalPointInRectangle(
                    _rt.parent as RectTransform, Input.mousePosition, null, out var local);
                var offset = Vector2.ClampMagnitude(local - _home, 26f);
                _target = _home + offset * 0.45f;
            }
            _rt.anchoredPosition = Vector2.Lerp(_rt.anchoredPosition, _target, Time.unscaledDeltaTime * 14f);
            _scale = Mathf.Lerp(_scale, _scaleTarget, Time.unscaledDeltaTime * 18f);
            _rt.localScale = Vector3.one * _scale;
        }

        public void OnPointerEnter(PointerEventData e) { _hover = true; _scaleTarget = 1.06f; }
        public void OnPointerExit(PointerEventData e) { _hover = false; _target = _home; _scaleTarget = 1f; }
        public void OnPointerDown(PointerEventData e) => _scaleTarget = 0.92f;
        public void OnPointerUp(PointerEventData e) => _scaleTarget = _hover ? 1.06f : 1f;
    }
}
