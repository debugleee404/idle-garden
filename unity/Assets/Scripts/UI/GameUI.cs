using UnityEngine;
using UnityEngine.UI;
using UnityEngine.EventSystems;
using SnowDuck.World;

namespace SnowDuck.UI
{
    // Code-built UI following the anti-AI-look guideline:
    // no card stacks, no emoji, one accent color, generous spacing,
    // bottom action bar + top-left status line only.
    public class GameUI : MonoBehaviour
    {
        Castle _castle;
        int _themeIndex;
        Text _themeLabel;
        Text _statusLabel;
        static GameUI _instance;
        int _score;

        public static void AddScore(int gained)
        {
            if (_instance == null) return;
            _instance._score += gained;
            _instance._statusLabel.text = $"나라 점수 {_instance._score}점";
        }

        public void Init(Castle castle, string status)
        {
            _instance = this;
            _castle = castle;
            var canvasGo = new GameObject("Canvas");
            var canvas = canvasGo.AddComponent<Canvas>();
            canvas.renderMode = RenderMode.ScreenSpaceOverlay;
            var scaler = canvasGo.AddComponent<CanvasScaler>();
            scaler.uiScaleMode = CanvasScaler.ScaleMode.ScaleWithScreenSize;
            scaler.referenceResolution = new Vector2(1080, 1920);
            scaler.screenMatchMode = CanvasScaler.ScreenMatchMode.MatchWidthOrHeight;
            // portrait phones match width, landscape/desktop match height: never clip
            scaler.matchWidthOrHeight = Camera.main != null && Camera.main.aspect > 1f ? 1f : 0f;
            canvasGo.AddComponent<GraphicRaycaster>();
            // Without an EventSystem, buttons never receive clicks.
            if (FindFirstObjectByType<EventSystem>() == null)
            {
                var es = new GameObject("EventSystem");
                es.AddComponent<EventSystem>();
                es.AddComponent<StandaloneInputModule>();
            }

            _statusLabel = MakeText(canvasGo.transform, status, 40, FontStyle.Bold,
                new Color(0.11f, 0.13f, 0.22f), new Vector2(0, 1), new Vector2(48, -64), TextAnchor.UpperLeft);

            // bottom bar: theme prev / name / next
            var bar = MakePanel(canvasGo.transform, new Vector2(0.5f, 0), new Vector2(0, 56), new Vector2(620, 92),
                new Color(1, 1, 1, 0.88f));
            MakeButton(bar.transform, "‹", new Vector2(-240, 0), () => CycleTheme(-1));
            _themeLabel = MakeText(bar.transform, CastleThemes.All[0].Name, 44, FontStyle.Bold,
                new Color(0.11f, 0.13f, 0.22f), new Vector2(0.5f, 0.5f), Vector2.zero, TextAnchor.MiddleCenter);
            MakeButton(bar.transform, "›", new Vector2(240, 0), () => CycleTheme(1));
        }

        void CycleTheme(int dir)
        {
            _themeIndex = (_themeIndex + dir + CastleThemes.All.Count) % CastleThemes.All.Count;
            var theme = CastleThemes.All[_themeIndex];
            _castle.ApplyTheme(theme);
            _themeLabel.text = theme.Name;
        }

        static GameObject MakePanel(Transform parent, Vector2 anchor, Vector2 pos, Vector2 size, Color color)
        {
            var go = new GameObject("Panel");
            go.transform.SetParent(parent, false);
            var img = go.AddComponent<Image>();
            img.color = color;
            var rt = go.GetComponent<RectTransform>();
            rt.anchorMin = rt.anchorMax = anchor;
            rt.anchoredPosition = pos;
            rt.sizeDelta = size;
            return go;
        }

        static Text MakeText(Transform parent, string content, int size, FontStyle style, Color color,
                             Vector2 anchor, Vector2 pos, TextAnchor align)
        {
            var go = new GameObject("Text");
            go.transform.SetParent(parent, false);
            var text = go.AddComponent<Text>();
            text.text = content;
            text.font = Resources.GetBuiltinResource<Font>("LegacyRuntime.ttf");
            text.fontSize = size;
            text.fontStyle = style;
            text.color = color;
            text.alignment = align;
            var rt = go.GetComponent<RectTransform>();
            rt.anchorMin = rt.anchorMax = anchor;
            rt.anchoredPosition = pos;
            rt.sizeDelta = new Vector2(640, 90);
            return text;
        }

        static void MakeButton(Transform parent, string label, Vector2 pos, UnityEngine.Events.UnityAction onClick)
        {
            var go = new GameObject("Button");
            go.transform.SetParent(parent, false);
            var img = go.AddComponent<Image>();
            img.color = new Color(0.36f, 0.49f, 0.69f, 1f);
            var btn = go.AddComponent<Button>();
            btn.onClick.AddListener(onClick);
            var rt = go.GetComponent<RectTransform>();
            rt.anchorMin = rt.anchorMax = new Vector2(0.5f, 0.5f);
            rt.anchoredPosition = pos;
            rt.sizeDelta = new Vector2(76, 68);
            MakeText(go.transform, label, 56, FontStyle.Bold, Color.white,
                new Vector2(0.5f, 0.5f), Vector2.zero, TextAnchor.MiddleCenter);
        }
    }
}
