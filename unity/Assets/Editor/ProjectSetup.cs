using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using SnowDuck.World;

namespace SnowDuck.Editor
{
    // One-click / headless setup: creates the main scene with Bootstrap.
    // Run from menu, or: Unity -batchmode -executeMethod SnowDuck.Editor.ProjectSetup.SetupAll
    public static class ProjectSetup
    {
        [MenuItem("SnowDuck/Setup Project")]
        public static void SetupAll()
        {
            var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
            var bootstrap = new GameObject("Bootstrap");
            bootstrap.AddComponent<Bootstrap>();
            System.IO.Directory.CreateDirectory("Assets/Scenes");
            EditorSceneManager.SaveScene(scene, "Assets/Scenes/Main.unity");
            EditorBuildSettings.scenes = new[] { new EditorBuildSettingsScene("Assets/Scenes/Main.unity", true) };
            AssetDatabase.SaveAssets();
            Debug.Log("[SnowDuck] Setup complete: Assets/Scenes/Main.unity");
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
