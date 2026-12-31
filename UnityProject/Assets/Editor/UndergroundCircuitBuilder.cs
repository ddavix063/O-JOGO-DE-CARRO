using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;
using Underground.Vehicle;
using Underground.World;

namespace Underground.EditorTools
{
    public static class UndergroundCircuitBuilder
    {
        private const string ScenePath = "Assets/Scenes/UNDERGROUND_Circuit.unity";

        [MenuItem("UNDERGROUND/Build Playable Circuit Prototype")]
        public static void Build()
        {
            EnsureFolder("Assets/Scenes");
            EnsureFolder("Assets/Materials");
            var scene = EditorSceneManager.NewScene(NewSceneSetup.DefaultGameObjects, NewSceneMode.Single);
            scene.name = "UNDERGROUND_Circuit";

            Material asphalt = MakeMaterial("Circuit_Asphalt", new Color(0.075f, 0.082f, 0.09f), 0.05f, 0.25f);
            Material paint = MakeMaterial("Circuit_Paint_White", new Color(0.88f, 0.89f, 0.86f), 0f, 0.15f);
            Material bodyPaint = MakeMaterial("Prototype_Car_Paint", new Color(0.025f, 0.12f, 0.34f), 0.72f, 0.72f);
            Material rubber = MakeMaterial("Prototype_Tire_Rubber", new Color(0.018f, 0.02f, 0.022f), 0f, 0.18f);

            var world = new GameObject("UNDERGROUND CIRCUIT");
            var trackObject = new GameObject("Asphalt Circuit");
            trackObject.transform.SetParent(world.transform);
            var circuit = trackObject.AddComponent<ProceduralCircuit>();
            var circuitSerialized = new SerializedObject(circuit);
            circuitSerialized.FindProperty("straightLength").floatValue = 155f;
            circuitSerialized.FindProperty("endRadius").floatValue = 48f;
            circuitSerialized.FindProperty("roadWidth").floatValue = 13f;
            circuitSerialized.ApplyModifiedPropertiesWithoutUndo();
            circuit.Build();
            trackObject.GetComponent<MeshRenderer>().sharedMaterial = asphalt;

            var ground = GameObject.CreatePrimitive(PrimitiveType.Plane);
            ground.name = "Grass Test Ground";
            ground.transform.SetParent(world.transform);
            ground.transform.position = new Vector3(0f, -0.35f, 0f);
            ground.transform.localScale = new Vector3(45f, 1f, 35f);
            ground.GetComponent<Renderer>().sharedMaterial = MakeMaterial("Circuit_Ground", new Color(0.12f, 0.19f, 0.12f), 0f, 0.1f);

            CreateStartLine(world.transform, paint);
            GameObject car = CreateCar(world.transform, bodyPaint, rubber);
            CreateCamera(car.transform);

            var sun = GameObject.Find("Directional Light");
            if (sun != null)
            {
                sun.transform.rotation = Quaternion.Euler(42f, -32f, 0f);
                Light light = sun.GetComponent<Light>();
                light.intensity = 1.25f;
                light.shadows = LightShadows.Soft;
            }

            EditorSceneManager.SaveScene(scene, ScenePath);
            AssetDatabase.SaveAssets();
            Selection.activeGameObject = car;
            Debug.Log("UNDERGROUND circuit prototype scene generated. Open the scene and press Play; tune and validate in Unity before calling it a release build.");
        }

        private static GameObject CreateCar(Transform parent, Material paint, Material rubber)
        {
            var root = new GameObject("Player - Prototype Coupe");
            root.transform.SetParent(parent);
            root.transform.position = new Vector3(0f, 0.95f, -48f);
            root.transform.rotation = Quaternion.identity;

            var body = root.AddComponent<Rigidbody>();
            body.mass = 1320f;
            body.drag = 0.015f;
            body.angularDrag = 0.55f;
            body.centerOfMass = new Vector3(0f, -0.42f, 0.05f);
            body.interpolation = RigidbodyInterpolation.Interpolate;
            body.collisionDetectionMode = CollisionDetectionMode.ContinuousDynamic;

            GameObject chassis = GameObject.CreatePrimitive(PrimitiveType.Cube);
            chassis.name = "Chassis";
            chassis.transform.SetParent(root.transform, false);
            chassis.transform.localPosition = new Vector3(0f, 0.05f, 0f);
            chassis.transform.localScale = new Vector3(1.82f, 0.52f, 4.05f);
            chassis.GetComponent<Renderer>().sharedMaterial = paint;

            GameObject cabin = GameObject.CreatePrimitive(PrimitiveType.Cube);
            cabin.name = "Cabin";
            cabin.transform.SetParent(root.transform, false);
            cabin.transform.localPosition = new Vector3(0f, 0.48f, -0.18f);
            cabin.transform.localScale = new Vector3(1.48f, 0.58f, 1.9f);
            cabin.GetComponent<Renderer>().sharedMaterial = paint;

            // The chassis primitives are visual; a single compound box collider keeps the body stable.
            Object.DestroyImmediate(chassis.GetComponent<BoxCollider>());
            Object.DestroyImmediate(cabin.GetComponent<BoxCollider>());
            var chassisCollider = root.AddComponent<BoxCollider>();
            chassisCollider.center = new Vector3(0f, 0.08f, 0f);
            chassisCollider.size = new Vector3(1.82f, 0.62f, 4.05f);

            WheelCollider fl, fr, rl, rr;
            Transform flv, frv, rlv, rrv;
            CreateWheel(root.transform, "Front Left", -0.83f, 1.27f, rubber, out fl, out flv);
            CreateWheel(root.transform, "Front Right", 0.83f, 1.27f, rubber, out fr, out frv);
            CreateWheel(root.transform, "Rear Left", -0.83f, -1.27f, rubber, out rl, out rlv);
            CreateWheel(root.transform, "Rear Right", 0.83f, -1.27f, rubber, out rr, out rrv);

            var controller = root.AddComponent<VehicleController>();
            var serialized = new SerializedObject(controller);
            serialized.FindProperty("readLegacyInput").boolValue = false;
            SerializedProperty axles = serialized.FindProperty("axles");
            axles.arraySize = 2;
            SetAxle(axles.GetArrayElementAtIndex(0), fl, fr, flv, frv, true, true, false);
            SetAxle(axles.GetArrayElementAtIndex(1), rl, rr, rlv, rrv, true, false, true);
            serialized.ApplyModifiedPropertiesWithoutUndo();

            root.AddComponent<VehicleInputRouter>();
            return root;
        }

        private static void CreateWheel(Transform parent, string name, float x, float z, Material rubber,
            out WheelCollider collider, out Transform visual)
        {
            var wheel = new GameObject(name + " WheelCollider");
            wheel.transform.SetParent(parent, false);
            wheel.transform.localPosition = new Vector3(x, -0.22f, z);
            collider = wheel.AddComponent<WheelCollider>();
            collider.radius = 0.34f;
            collider.mass = 20f;
            collider.wheelDampingRate = 0.35f;
            collider.suspensionDistance = 0.22f;
            JointSpring spring = collider.suspensionSpring;
            spring.spring = 36000f;
            spring.damper = 4600f;
            spring.targetPosition = 0.52f;
            collider.suspensionSpring = spring;
            collider.forceAppPointDistance = 0.12f;
            collider.ConfigureVehicleSubsteps(5f, 12, 15);

            var tire = GameObject.CreatePrimitive(PrimitiveType.Cylinder);
            tire.name = name + " Tire Visual";
            tire.transform.SetParent(parent, false);
            tire.transform.localPosition = wheel.transform.localPosition;
            tire.transform.localRotation = Quaternion.Euler(0f, 0f, 90f);
            tire.transform.localScale = new Vector3(0.68f, 0.14f, 0.68f);
            tire.GetComponent<Renderer>().sharedMaterial = rubber;
            Object.DestroyImmediate(tire.GetComponent<Collider>());
            visual = tire.transform;
        }

        private static void SetAxle(SerializedProperty axle, WheelCollider left, WheelCollider right,
            Transform leftVisual, Transform rightVisual, bool motor, bool steering, bool handbrake)
        {
            axle.FindPropertyRelative("leftWheel").objectReferenceValue = left;
            axle.FindPropertyRelative("rightWheel").objectReferenceValue = right;
            axle.FindPropertyRelative("leftVisual").objectReferenceValue = leftVisual;
            axle.FindPropertyRelative("rightVisual").objectReferenceValue = rightVisual;
            axle.FindPropertyRelative("motor").boolValue = motor;
            axle.FindPropertyRelative("steering").boolValue = steering;
            axle.FindPropertyRelative("handbrake").boolValue = handbrake;
        }

        private static void CreateCamera(Transform target)
        {
            Camera camera = Camera.main;
            if (camera == null)
            {
                var cameraObject = new GameObject("Main Camera");
                cameraObject.tag = "MainCamera";
                camera = cameraObject.AddComponent<Camera>();
                cameraObject.AddComponent<AudioListener>();
            }
            camera.transform.position = target.position + new Vector3(0f, 3f, -7f);
            var follow = camera.GetComponent<Underground.CameraSystem.VehicleChaseCamera>();
            if (follow == null) follow = camera.gameObject.AddComponent<Underground.CameraSystem.VehicleChaseCamera>();
            var serialized = new SerializedObject(follow);
            serialized.FindProperty("target").objectReferenceValue = target;
            serialized.ApplyModifiedPropertiesWithoutUndo();
        }

        private static void CreateStartLine(Transform parent, Material material)
        {
            var line = GameObject.CreatePrimitive(PrimitiveType.Cube);
            line.name = "Start Finish Line";
            line.transform.SetParent(parent);
            line.transform.position = new Vector3(0f, 0.265f, -48f);
            line.transform.localScale = new Vector3(12.8f, 0.018f, 0.55f);
            line.GetComponent<Renderer>().sharedMaterial = material;
        }

        private static Material MakeMaterial(string name, Color color, float metallic, float smoothness)
        {
            string path = "Assets/Materials/" + name + ".mat";
            Material material = AssetDatabase.LoadAssetAtPath<Material>(path);
            if (material == null)
            {
                Shader shader = Shader.Find("Universal Render Pipeline/Lit");
                if (shader == null) shader = Shader.Find("Standard");
                material = new Material(shader);
                AssetDatabase.CreateAsset(material, path);
            }
            if (material.HasProperty("_BaseColor")) material.SetColor("_BaseColor", color);
            else material.color = color;
            if (material.HasProperty("_Metallic")) material.SetFloat("_Metallic", metallic);
            if (material.HasProperty("_Smoothness")) material.SetFloat("_Smoothness", smoothness);
            EditorUtility.SetDirty(material);
            return material;
        }

        private static void EnsureFolder(string path)
        {
            if (AssetDatabase.IsValidFolder(path)) return;
            string parent = System.IO.Path.GetDirectoryName(path).Replace("\\", "/");
            string folder = System.IO.Path.GetFileName(path);
            if (!AssetDatabase.IsValidFolder(parent)) EnsureFolder(parent);
            AssetDatabase.CreateFolder(parent, folder);
        }
    }
}