using System.IO;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;

namespace Underground.EditorTools
{
    public static class UndergroundProjectSetup
    {
        [MenuItem("UNDERGROUND/Prepare Development Sandbox")]
        public static void PrepareSandbox()
        {
            EnsureFolder("Assets/Scenes");
            EnsureFolder("Assets/Prefabs");
            EnsureFolder("Assets/Materials");
            EnsureFolder("Assets/Imported");
            EnsureFolder("Assets/Audio");
            EnsureFolder("Assets/Art");

            var scene = EditorSceneManager.NewScene(NewSceneSetup.DefaultGameObjects, NewSceneMode.Single);
            scene.name = "UNDERGROUND_Sandbox";

            var sun = GameObject.Find("Directional Light");
            if (sun != null)
            {
                sun.name = "Sun - Day Night Cycle";
                var light = sun.GetComponent<Light>();
                light.intensity = 1.15f;
                light.shadows = LightShadows.Soft;

                var cycle = sun.AddComponent<Underground.World.DayNightCycle>();
                var serialized = new SerializedObject(cycle);
                serialized.FindProperty("sun").objectReferenceValue = light;
                serialized.ApplyModifiedPropertiesWithoutUndo();
            }

            var camera = Camera.main;
            if (camera != null)
            {
                camera.name = "Vehicle Chase Camera";
                camera.transform.position = new Vector3(0f, 4f, -8f);
                camera.transform.rotation = Quaternion.Euler(12f, 0f, 0f);
                camera.gameObject.AddComponent<Underground.CameraSystem.VehicleChaseCamera>();
            }

            var world = new GameObject("UNDERGROUND World");
            var spawn = new GameObject("Player Vehicle Spawn");
            spawn.transform.SetParent(world.transform);
            spawn.transform.position = new Vector3(0f, 1f, 0f);
            spawn.transform.rotation = Quaternion.identity;

            var track = new GameObject("Development Track - Graybox");
            track.transform.SetParent(world.transform);
            CreateRoadSegment(track.transform, "Main Straight", new Vector3(0f, -0.12f, 35f), new Vector3(12f, 0.2f, 70f));
            CreateRoadSegment(track.transform, "Return Straight", new Vector3(34f, -0.12f, 0f), new Vector3(12f, 0.2f, 70f), 90f);
            CreateRoadSegment(track.transform, "Connector A", new Vector3(17f, -0.12f, 35f), new Vector3(12f, 0.2f, 34f), 90f);
            CreateRoadSegment(track.transform, "Connector B", new Vector3(17f, -0.12f, -35f), new Vector3(12f, 0.2f, 34f), 90f);

            var ground = GameObject.CreatePrimitive(PrimitiveType.Plane);
            ground.name = "Sandbox Ground";
            ground.transform.SetParent(world.transform);
            ground.transform.position = new Vector3(15f, -0.3f, 0f);
            ground.transform.localScale = new Vector3(12f, 1f, 12f);

            EditorSceneManager.SaveScene(scene, "Assets/Scenes/UNDERGROUND_Sandbox.unity");
            AssetDatabase.SaveAssets();
            Selection.activeGameObject = spawn;
            Debug.Log("UNDERGROUND sandbox prepared. This is a physics graybox, not final environment art.");
        }

        private static void CreateRoadSegment(Transform parent, string name, Vector3 position, Vector3 scale, float rotationY = 0f)
        {
            var road = GameObject.CreatePrimitive(PrimitiveType.Cube);
            road.name = name;
            road.transform.SetParent(parent);
            road.transform.position = position;
            road.transform.rotation = Quaternion.Euler(0f, rotationY, 0f);
            road.transform.localScale = scale;
        }

        private static void EnsureFolder(string path)
        {
            if (AssetDatabase.IsValidFolder(path)) return;
            string parent = Path.GetDirectoryName(path).Replace("\\", "/");
            string folder = Path.GetFileName(path);
            if (!AssetDatabase.IsValidFolder(parent)) EnsureFolder(parent);
            AssetDatabase.CreateFolder(parent, folder);
        }
    }
}
