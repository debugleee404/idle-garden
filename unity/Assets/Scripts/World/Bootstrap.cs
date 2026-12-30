using System.Collections;
using UnityEngine;
using SnowDuck.Core;
using SnowDuck.UI;
using SnowDuck.Battle;
using UnityEngine.Rendering;
using UnityEngine.Rendering.Universal;

namespace SnowDuck.World
{
    // Single entry point: attach to an empty GameObject in an empty scene.
    // Everything (camera, light, ground, castle, characters, snowfall)
    // is built from code, so Muse can change the whole game via scripts.
    public class Bootstrap : MonoBehaviour
    {
        public NationId MyNation = NationId.Duck;

        void Start()
        {
            BuildCameraAndLight();
            BuildGround();
            var castle = CastleBuilder.Build(MyNation, new Vector3(0, 0, 0));
            StartCoroutine(DemoStacking(castle));
            Snowfall.Create();
            // enemy castle + slingshot aiming demo
            var enemy = CastleBuilder.Build(NationId.Penguin, new Vector3(0, 0, 22f));
            enemy.transform.rotation = Quaternion.Euler(0, 180f, 0);
            StartCoroutine(StackEnemy(enemy));
            var launch = new GameObject("LaunchPoint");
            launch.transform.position = new Vector3(0, 1.6f, -5.5f);
            var sling = new GameObject("Slingshot").AddComponent<SlingshotController>();
            sling.LaunchPoint = launch.transform;
            sling.TargetCastle = enemy;

            GameUI.BattleRequested = () =>
            {
                var orbit = FindFirstObjectByType<CameraOrbit>();
                if (orbit != null) { orbit.Target = new Vector3(0, 1.9f, 10f); }
            };
            var station = CraftStation.Build(new Vector3(-7.6f, 0, -2.5f));
            GameUI.CraftRequested = () => StartCoroutine(station.Craft(MoldId.Duck, MyNation, 2.2f, null));
            StartCoroutine(CraftDemo(station));

            var ui = new GameObject("GameUI").AddComponent<GameUI>();
            ui.Init(castle, GameData.Nations[MyNation].Name);
        }

        void BuildCameraAndLight()
        {
            var camGo = new GameObject("Main Camera");
            var cam = camGo.AddComponent<Camera>();
            cam.tag = "MainCamera";
            camGo.transform.position = new Vector3(0, 4.6f, -11.5f);
            camGo.transform.LookAt(new Vector3(0, 1.9f, 0));
            camGo.AddComponent<CameraOrbit>();
            cam.clearFlags = CameraClearFlags.SolidColor;
            cam.backgroundColor = new Color(0.68f, 0.84f, 0.96f);

            var sun = new GameObject("Sun").AddComponent<Light>();
            sun.type = LightType.Directional;
            sun.intensity = 0.95f;
            sun.color = new Color(1f, 0.96f, 0.88f);
            sun.shadows = LightShadows.Soft;
            sun.transform.rotation = Quaternion.Euler(48f, -32f, 0);

            RenderSettings.ambientLight = new Color(0.55f, 0.63f, 0.78f);
            RenderSettings.fog = true;
            RenderSettings.fogColor = new Color(0.68f, 0.8f, 0.94f);
            RenderSettings.fogDensity = 0.008f;
            BuildPostProcessing(camGo);
        }

        void BuildPostProcessing(GameObject camGo)
        {
            var camData = camGo.GetComponent<UniversalAdditionalCameraData>()
                          ?? camGo.AddComponent<UniversalAdditionalCameraData>();
            camData.renderPostProcessing = true;

            var profile = ScriptableObject.CreateInstance<VolumeProfile>();
            var bloom = profile.Add<Bloom>();
            bloom.intensity.Override(0.55f);
            bloom.threshold.Override(0.85f);
            var vignette = profile.Add<Vignette>();
            vignette.intensity.Override(0.16f);
            var color = profile.Add<ColorAdjustments>();
            color.saturation.Override(14f);
            color.postExposure.Override(-0.55f);
            color.contrast.Override(6f);

            var volumeGo = new GameObject("PostProcess");
            var volume = volumeGo.AddComponent<Volume>();
            volume.isGlobal = true;
            volume.profile = profile;
        }

        void BuildGround()
        {
            var ground = GameObject.CreatePrimitive(PrimitiveType.Plane);
            ground.transform.localScale = new Vector3(6, 1, 6);
            ground.GetComponent<Renderer>().material = Materials.Ground;
            // distant hills
            for (int i = 0; i < 5; i++)
            {
                var hill = GameObject.CreatePrimitive(PrimitiveType.Sphere);
                hill.transform.position = new Vector3(-18 + i * 9, -2.4f, 14 + (i % 2) * 4);
                hill.transform.localScale = new Vector3(11, 5.5f, 7);
                hill.GetComponent<Renderer>().material = Materials.Color("#DCEBF8", 0.3f);
                Destroy(hill.GetComponent<Collider>());
            }
        }

        IEnumerator StackEnemy(Castle enemy)
        {
            var molds = new[] { MoldId.Penguin, MoldId.Duck, MoldId.Cat, MoldId.Bear, MoldId.Rabbit, MoldId.Penguin,
                                MoldId.Duck, MoldId.Snowman, MoldId.Cat, MoldId.Penguin, MoldId.Bear, MoldId.Duck };
            for (int i = 0; i < molds.Length; i++)
            {
                yield return enemy.StackDuck(molds[i], NationId.Penguin, i % GameData.CastleCols, i / GameData.CastleCols);
            }
            yield return enemy.SprayWater(1, 0);
            yield return enemy.SprayWater(4, 0);
            yield return enemy.SprayWater(4, 0);
        }

        IEnumerator CraftDemo(CraftStation station)
        {
            yield return new WaitForSeconds(1.2f);
            yield return station.Craft(MoldId.Duck, MyNation, 2.2f, null);
            yield return new WaitForSeconds(0.8f);
            yield return station.Craft(MoldId.Cat, MyNation, 2.2f, null);
        }

        IEnumerator DemoStacking(Castle castle)
        {
            var molds = new[] { MoldId.Duck, MoldId.Rabbit, MoldId.Cat, MoldId.Bear, MoldId.Penguin, MoldId.Snowman };
            int idx = 0;
            foreach (var mold in molds)
            {
                int col = idx % GameData.CastleCols;
                int row = idx / GameData.CastleCols;
                yield return castle.StackDuck(mold, MyNation, col, row);
                yield return new WaitForSeconds(0.35f);
                idx++;
            }
            yield return new WaitForSeconds(0.6f);
            yield return castle.SprayWater(0, 0);
            yield return castle.SprayWater(1, 0);
        }
    }
}
