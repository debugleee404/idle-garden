using UnityEngine;

namespace SnowDuck.World
{
    // All sounds synthesized in code: no audio files needed.
    public class SoundBank : MonoBehaviour
    {
        static SoundBank _instance;
        AudioSource _source;
        AudioClip _throw, _hit, _crack, _pop, _stamp, _splash;

        public static void Play(string name)
        {
            if (_instance == null)
            {
                var go = new GameObject("SoundBank");
                _instance = go.AddComponent<SoundBank>();
                _instance.Build();
            }
            var clip = name switch
            {
                "throw" => _instance._throw,
                "hit" => _instance._hit,
                "crack" => _instance._crack,
                "pop" => _instance._pop,
                "stamp" => _instance._stamp,
                "splash" => _instance._splash,
                _ => null
            };
            if (clip != null) _instance._source.PlayOneShot(clip);
        }

        void Build()
        {
            _source = gameObject.AddComponent<AudioSource>();
            _throw = Noise(0.35f, 900f, 2400f, 0.25f);      // whoosh up
            _hit = Tone(0.28f, 140f, 55f, 0.8f, noise: 0.5f); // snow thud
            _crack = Noise(0.18f, 3200f, 900f, 0.5f);        // ice crack
            _pop = Tone(0.16f, 520f, 980f, 0.55f);           // duck pop out
            _stamp = Tone(0.22f, 200f, 80f, 0.7f, noise: 0.35f);
            _splash = Noise(0.5f, 1400f, 500f, 0.35f);       // water spray
        }

        static AudioClip Tone(float seconds, float fromHz, float toHz, float volume, float noise = 0f)
        {
            int rate = 44100;
            int count = (int)(rate * seconds);
            var data = new float[count];
            float phase = 0f;
            var rng = new System.Random(7);
            for (int i = 0; i < count; i++)
            {
                float t = i / (float)count;
                float hz = Mathf.Lerp(fromHz, toHz, t);
                phase += hz / rate * Mathf.PI * 2f;
                float env = Mathf.Sin(t * Mathf.PI);
                float sample = Mathf.Sin(phase) * (1f - noise)
                             + (float)(rng.NextDouble() * 2 - 1) * noise;
                data[i] = sample * env * volume;
            }
            var clip = AudioClip.Create("tone", count, 1, rate, false);
            clip.SetData(data, 0);
            return clip;
        }

        static AudioClip Noise(float seconds, float fromHz, float toHz, float volume)
        {
            int rate = 44100;
            int count = (int)(rate * seconds);
            var data = new float[count];
            var rng = new System.Random(11);
            float low = 0f;
            for (int i = 0; i < count; i++)
            {
                float t = i / (float)count;
                float hz = Mathf.Lerp(fromHz, toHz, t);
                float alpha = Mathf.Clamp01(hz / rate * 6f);
                float white = (float)(rng.NextDouble() * 2 - 1);
                low += alpha * (white - low);
                float env = Mathf.Sin(t * Mathf.PI);
                data[i] = low * env * volume * 2.2f;
            }
            var clip = AudioClip.Create("noise", count, 1, rate, false);
            clip.SetData(data, 0);
            return clip;
        }
    }
}
