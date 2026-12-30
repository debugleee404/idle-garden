using UnityEngine;
using UnityEngine.UI;
using UnityEngine.EventSystems;
using SnowDuck.Core;
using SnowDuck.World;

namespace SnowDuck.UI
{
    // Main screen UI per Antigravity spec (docs/ui-mockup/MAIN-SCREEN-SPEC.md):
    // white + deep navy #1C2138 + single accent #5B7DB1, two font sizes,
    // top status line, circular action buttons, bottom theme bar with dots.
    public class GameUI : MonoBehaviour
    {
        static readonly Color Navy = new Color(0.11f, 0.13f, 0.22f, 1f);
        static readonly Color Accent = new Color(0.36f, 0.49f, 0.69f, 1f);

        Castle _castle;
        int _themeIndex;
        Text _themeLabel;
        Text _scoreLabel;
        Image[] _dots;
        static GameUI _instance;
        public static System.Action BattleRequested;
        public static System.Action CraftRequested;
        int _score;

        public static void AddScore(int gained)
        {
            if (_instance == null) return;
            _instance._score += gained;
            _instance._scoreLabel.text = _instance._score.ToString("N0");
        }

        public void Init(Castle castle, string nationName)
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
            scaler.matchWidthOrHeight = Camera.main != null && Camera.main.aspect > 1f ? 1f : 0f;
            canvasGo.AddComponent<GraphicRaycaster>();
            if (FindFirstObjectByType<EventSystem>() == null)
            {
                var es = new GameObject("EventSystem");
                es.AddComponent<EventSystem>();
                es.AddComponent<StandaloneInputModule>();
            }

            // top status line, no card background
            MakeLabel(canvasGo.transform, nationName, 44, FontStyle.Bold, Navy,
                new Vector2(0, 1), new Vector2(48, -72), new Vector2(420, 72), TextAnchor.MiddleLeft);
            MakeLabel(canvasGo.transform, "건설 기간", 32, FontStyle.Normal, Navy,
                new Vector2(0, 1), new Vector2(360, -72), new Vector2(280, 72), TextAnchor.MiddleLeft);
            _scoreLabel = MakeLabel(canvasGo.transform, "0", 32, FontStyle.Bold, Navy,
                new Vector2(1, 1), new Vector2(-48, -72), new Vector2(280, 72), TextAnchor.MiddleRight);

            // circular action buttons, right side stacked
            MakeCircleButton(canvasGo.transform, "전투", new Vector2(-48 - 80, 496 + 80), () => BattleRequested?.Invoke());
            MakeCircleButton(canvasGo.transform, "제작", new Vector2(-48 - 80, 288 + 80), () => CraftRequested?.Invoke());

            // bottom theme bar
            var bar = new GameObject("ThemeBar");
            bar.transform.SetParent(canvasGo.transform, false);
            var barImg = bar.AddComponent<Image>();
            barImg.color = new Color(1, 1, 1, 0.92f);
            var barRt = bar.GetComponent<RectTransform>();
            barRt.anchorMin = new Vector2(0.5f, 0);
            barRt.anchorMax = new Vector2(0.5f, 0);
            barRt.anchoredPosition = new Vector2(0, 72 + 84);
            barRt.sizeDelta = new Vector2(984, 168);

            MakeArrowButton(bar.transform, "‹", new Vector2(-396, 0), () => StepTheme(-1));
            MakeArrowButton(bar.transform, "›", new Vector2(396, 0), () => StepTheme(1));
            _themeLabel = MakeLabel(bar.transform, CastleThemes.All[0].Name, 44, FontStyle.Bold, Navy,
                new Vector2(0.5f, 0.5f), new Vector2(0, 22), new Vector2(520, 72), TextAnchor.MiddleCenter);

            new GameObject("DamageHud").AddComponent<DamageHud>().Init(canvas);

            _dots = new Image[CastleThemes.All.Count];
            for (int i = 0; i < _dots.Length; i++)
            {
                var dot = new GameObject($"Dot{i}");
                dot.transform.SetParent(bar.transform, false);
                var img = dot.AddComponent<Image>();
                img.color = i == 0 ? Accent : new Color(Navy.r, Navy.g, Navy.b, 0.12f);
                var rt = dot.GetComponent<RectTransform>();
                rt.anchorMin = rt.anchorMax = new Vector2(0.5f, 0.5f);
                rt.anchoredPosition = new Vector2((i - 2) * 32, -44);
                rt.sizeDelta = new Vector2(14, 14);
                _dots[i] = img;
            }
        }

        void StepTheme(int delta)
        {
            _themeIndex = (_themeIndex + delta + CastleThemes.All.Count) % CastleThemes.All.Count;
            var theme = CastleThemes.All[_themeIndex];
            _themeLabel.text = theme.Name;
            for (int i = 0; i < _dots.Length; i++)
                _dots[i].color = i == _themeIndex ? Accent : new Color(Navy.r, Navy.g, Navy.b, 0.12f);
            _castle.ApplyTheme(theme);
        }

        Text MakeLabel(Transform parent, string text, int size, FontStyle style, Color color,
            Vector2 anchor, Vector2 pos, Vector2 sizeDelta, TextAnchor align)
        {
            var go = new GameObject("Label");
            go.transform.SetParent(parent, false);
            var label = go.AddComponent<Text>();
            label.text = text;
            label.font = Resources.GetBuiltinResource<Font>("LegacyRuntime.ttf");
            label.fontSize = size;
            label.fontStyle = style;
            label.color = color;
            label.alignment = align;
            var rt = go.GetComponent<RectTransform>();
            rt.anchorMin = rt.anchorMax = anchor;
            rt.pivot = new Vector2(anchor.x, anchor.y);
            rt.anchoredPosition = pos;
            rt.sizeDelta = sizeDelta;
            return label;
        }

        void MakeCircleButton(Transform parent, string text, Vector2 pos, UnityEngine.Events.UnityAction onClick)
        {
            var go = new GameObject(text + "Button");
            go.transform.SetParent(parent, false);
            var img = go.AddComponent<Image>();
            img.sprite = CircleSprite();
            img.color = Accent;
            var button = go.AddComponent<Button>();
            button.targetGraphic = img;
            button.onClick.AddListener(onClick);
            var rt = go.GetComponent<RectTransform>();
            rt.anchorMin = rt.anchorMax = new Vector2(1, 0);
            rt.pivot = new Vector2(0.5f, 0.5f);
            rt.anchoredPosition = pos;
            rt.sizeDelta = new Vector2(160, 160);
            MakeLabel(go.transform, text, 32, FontStyle.Bold, Color.white,
                new Vector2(0.5f, 0.5f), Vector2.zero, new Vector2(160, 64), TextAnchor.MiddleCenter);
        }

        static Sprite _circle;
        static Sprite CircleSprite()
        {
            if (_circle != null) return _circle;
            int size = 128;
            var tex = new Texture2D(size, size);
            for (int y = 0; y < size; y++)
            for (int x = 0; x < size; x++)
            {
                float d = Vector2.Distance(new Vector2(x, y), new Vector2(size / 2f, size / 2f)) / (size / 2f);
                tex.SetPixel(x, y, d <= 0.96f ? Color.white : new Color(1, 1, 1, Mathf.Clamp01((1f - d) / 0.04f)));
            }
            tex.Apply();
            _circle = Sprite.Create(tex, new Rect(0, 0, size, size), new Vector2(0.5f, 0.5f));
            return _circle;
        }

        void MakeArrowButton(Transform parent, string text, Vector2 pos, UnityEngine.Events.UnityAction onClick)
        {
            var go = new GameObject("Arrow");
            go.transform.SetParent(parent, false);
            var img = go.AddComponent<Image>();
            img.sprite = CircleSprite();
            img.color = Accent;
            var button = go.AddComponent<Button>();
            button.targetGraphic = img;
            button.onClick.AddListener(onClick);
            var rt = go.GetComponent<RectTransform>();
            rt.anchorMin = rt.anchorMax = new Vector2(0.5f, 0.5f);
            rt.anchoredPosition = pos;
            rt.sizeDelta = new Vector2(120, 120);
            MakeLabel(go.transform, text, 64, FontStyle.Bold, Color.white,
                new Vector2(0.5f, 0.5f), new Vector2(0, 4), new Vector2(120, 96), TextAnchor.MiddleCenter);
        }
    }
}
