using System.Collections;
using UnityEngine;
using UnityEngine.UI;

namespace SnowDuck.UI
{
    // Damage windows for both castles + floating HIT feedback.
    public class DamageHud : MonoBehaviour
    {
        static DamageHud _instance;
        Image _myBar, _enemyBar;
        Text _myText, _enemyText;
        Canvas _canvas;
        int _myHp = 100, _enemyHp = 100;

        public static void Damage(bool enemy, int amount, Vector3 worldPoint)
        {
            if (_instance == null) return;
            if (enemy) _instance._enemyHp = Mathf.Max(0, _instance._enemyHp - amount);
            else _instance._myHp = Mathf.Max(0, _instance._myHp - amount);
            _instance.Refresh();
            _instance.StartCoroutine(_instance.FloatHit(worldPoint, amount));
        }

        public void Init(Canvas canvas)
        {
            _instance = this;
            _canvas = canvas;
            BuildWindow("우리 성", new Vector2(48, -168), new Vector2(0, 1), out _myBar, out _myText);
            BuildWindow("상대 성", new Vector2(-48, -168), new Vector2(1, 1), out _enemyBar, out _enemyText);
            Refresh();
        }

        void BuildWindow(string title, Vector2 pos, Vector2 anchor, out Image bar, out Text text)
        {
            var root = new GameObject(title + "Damage");
            root.transform.SetParent(_canvas.transform, false);
            var rt = root.GetComponent<RectTransform>() ?? root.AddComponent<RectTransform>();
            rt.anchorMin = rt.anchorMax = anchor;
            rt.pivot = new Vector2(anchor.x, 1);
            rt.anchoredPosition = pos;
            rt.sizeDelta = new Vector2(360, 84);

            var bg = root.AddComponent<Image>();
            bg.color = new Color(1, 1, 1, 0.88f);

            var titleGo = new GameObject("Title");
            titleGo.transform.SetParent(root.transform, false);
            var titleText = titleGo.AddComponent<Text>();
            titleText.text = title;
            titleText.font = Resources.GetBuiltinResource<Font>("LegacyRuntime.ttf");
            titleText.fontSize = 28;
            titleText.fontStyle = FontStyle.Bold;
            titleText.color = new Color(0.11f, 0.13f, 0.22f);
            var trt = titleGo.GetComponent<RectTransform>();
            trt.anchorMin = new Vector2(0, 1); trt.anchorMax = new Vector2(1, 1);
            trt.pivot = new Vector2(0.5f, 1);
            trt.anchoredPosition = new Vector2(0, -6);
            trt.sizeDelta = new Vector2(0, 36);
            titleText.alignment = TextAnchor.MiddleCenter;

            var barBg = new GameObject("BarBg");
            barBg.transform.SetParent(root.transform, false);
            barBg.AddComponent<Image>().color = new Color(0.11f, 0.13f, 0.22f, 0.14f);
            var brt = barBg.GetComponent<RectTransform>();
            brt.anchorMin = new Vector2(0, 0); brt.anchorMax = new Vector2(1, 0);
            brt.pivot = new Vector2(0.5f, 0);
            brt.anchoredPosition = new Vector2(0, 10);
            brt.sizeDelta = new Vector2(-32, 22);

            var barGo = new GameObject("Bar");
            barGo.transform.SetParent(barBg.transform, false);
            bar = barGo.AddComponent<Image>();
            bar.color = new Color(0.36f, 0.49f, 0.69f);
            var frt = barGo.GetComponent<RectTransform>();
            frt.anchorMin = new Vector2(0, 0); frt.anchorMax = new Vector2(1, 1);
            frt.offsetMin = Vector2.zero; frt.offsetMax = Vector2.zero;

            var textGo = new GameObject("Hp");
            textGo.transform.SetParent(root.transform, false);
            text = textGo.AddComponent<Text>();
            text.font = Resources.GetBuiltinResource<Font>("LegacyRuntime.ttf");
            text.fontSize = 24;
            text.fontStyle = FontStyle.Bold;
            text.color = Color.white;
            text.alignment = TextAnchor.MiddleCenter;
            var hrt = textGo.GetComponent<RectTransform>();
            hrt.anchorMin = new Vector2(0, 0); hrt.anchorMax = new Vector2(1, 0);
            hrt.pivot = new Vector2(0.5f, 0);
            hrt.anchoredPosition = new Vector2(0, 8);
            hrt.sizeDelta = new Vector2(0, 26);
        }

        void Refresh()
        {
            SetBar(_myBar, _myHp); SetBar(_enemyBar, _enemyHp);
            _myText.text = $"{_myHp} / 100";
            _enemyText.text = $"{_enemyHp} / 100";
        }

        void SetBar(Image bar, int hp)
        {
            var rt = bar.GetComponent<RectTransform>();
            rt.anchorMax = new Vector2(hp / 100f, 1);
            bar.color = hp > 50 ? new Color(0.36f, 0.49f, 0.69f)
                      : hp > 25 ? new Color(0.92f, 0.62f, 0.25f)
                      : new Color(0.88f, 0.32f, 0.28f);
        }

        IEnumerator FloatHit(Vector3 worldPoint, int amount)
        {
            var go = new GameObject("HitText");
            go.transform.SetParent(_canvas.transform, false);
            var text = go.AddComponent<Text>();
            text.text = amount >= 10 ? $"HIT! -{amount}" : $"CRACK -{amount}";
            text.font = Resources.GetBuiltinResource<Font>("LegacyRuntime.ttf");
            text.fontSize = amount >= 10 ? 64 : 44;
            text.fontStyle = FontStyle.Bold;
            text.color = amount >= 10 ? new Color(0.88f, 0.32f, 0.28f) : new Color(0.36f, 0.49f, 0.69f);
            text.alignment = TextAnchor.MiddleCenter;
            var rt = go.GetComponent<RectTransform>();
            rt.sizeDelta = new Vector2(480, 96);

            float t = 0f;
            while (t < 1f)
            {
                t += Time.unscaledDeltaTime / 0.9f;
                var screen = Camera.main.WorldToScreenPoint(worldPoint + Vector3.up * (1f + t * 1.4f));
                RectTransformUtility.ScreenPointToLocalPointInRectangle(
                    _canvas.GetComponent<RectTransform>(), screen, null, out var local);
                rt.anchoredPosition = local;
                float pop = t < 0.18f ? Mathf.Lerp(0.6f, 1.15f, t / 0.18f) : Mathf.Lerp(1.15f, 1f, (t - 0.18f) / 0.82f);
                rt.localScale = Vector3.one * pop;
                var c = text.color; c.a = 1f - Mathf.SmoothStep(0.55f, 1f, t); text.color = c;
                yield return null;
            }
            Destroy(go);
        }
    }
}
