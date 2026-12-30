using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.Rendering.Universal;
using SnowDuck.World;

namespace SnowDuck.Editor
{
    // One-click / headless setup: URP pipeline asset + main scene with Bootstrap.
    // Run from menu, or: Unity -batchmode -executeMethod SnowDuck.Editor.ProjectSetup.SetupAll
    public static class ProjectSetup
    {
        [MenuItem("SnowDuck/Setup Project")]
        public static void SetupAll()
        {
            SetupRenderPipeline();
            var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
            var bootstrap = new GameObject("Bootstrap");
            bootstrap.AddComponent<Bootstrap>();
            System.IO.Directory.CreateDirectory("Assets/Scenes");
            EditorSceneManager.SaveScene(scene, "Assets/Scenes/Main.unity");
            EditorBuildSettings.scenes = new[] { new EditorBuildSettingsScene("Assets/Scenes/Main.unity", true) };
            AssetDatabase.SaveAssets();
            Debug.Log("[SnowDuck] Setup complete: URP + Assets/Scenes/Main.unity");
        }

        static void SetupRenderPipeline()
        {
            const string dir = "Assets/Settings";
            System.IO.Directory.CreateDirectory(dir);

            var rendererData = AssetDatabase.LoadAssetAtPath<UniversalRendererData>($"{dir}/Renderer.asset");
            if (rendererData == null)
            {
                rendererData = ScriptableObject.CreateInstance<UniversalRendererData>();
                AssetDatabase.CreateAsset(rendererData, $"{dir}/Renderer.asset");
            }

            var pipeline = AssetDatabase.LoadAssetAtPath<UniversalRenderPipelineAsset>($"{dir}/URP.asset");
            if (pipeline == null)
            {
                pipeline = UniversalRenderPipelineAsset.Create(rendererData);
                AssetDatabase.CreateAsset(pipeline, $"{dir}/URP.asset");
            }
            pipeline.shadowDistance = 60f;
            pipeline.msaaSampleCount = 4;

            GraphicsSettings.defaultRenderPipeline = pipeline;
            QualitySettings.renderPipeline = pipeline;
            EditorUtility.SetDirty(pipeline);
        }

        public static void BuildAndroid()
        {
            SetupAll();
            var report = BuildPipeline.BuildPlayer(new BuildPlayerOptions
            {
                scenes = new[] { "Assets/Scenes/Main.unity" },
                locationPathName = "Builds/Android/snow-duck.apk",
                target = BuildTarget.Android,
                options = BuildOptions.None,
            });
            Debug.Log($"[SnowDuck] Build result: {report.summary.result}");
            if (report.summary.result != UnityEditor.Build.Reporting.BuildResult.Succeeded)
                EditorApplication.Exit(1);
        }
    }
}
