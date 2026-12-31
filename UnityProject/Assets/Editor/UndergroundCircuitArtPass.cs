using UnityEditor;
using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.UI;
using Underground.Racing;
using Underground.World;

namespace Underground.EditorTools
{
    /// <summary>
    /// Adds a complete procedural motorsport dressing pass to the generated circuit.
    /// Uses Unity primitives only, so the pass has no external asset dependencies.
    /// </summary>
    public static class UndergroundCircuitArtPass
    {
        private const string RootName = "UNDERGROUND ART PASS";

        [MenuItem("UNDERGROUND/Apply Circuit Art Pass")]
        public static void Apply()
        {
            ProceduralCircuit circuit = Object.FindObjectOfType<ProceduralCircuit>();
            if (circuit == null)
            {
                Debug.LogError("Build the circuit first: UNDERGROUND > Build Playable Circuit Prototype.");
                return;
            }

            GameObject old = GameObject.Find(RootName);
            if (old != null) Object.DestroyImmediate(old);

            var root = new GameObject(RootName);
            Material grass = Mat("Art_InfieldGrass", new Color(0.12f, 0.22f, 0.13f), 0f, 0.15f);
            Material curbRed = Mat("Art_CurbRed", new Color(0.78f, 0.045f, 0.035f), 0.1f, 0.28f);
            Material curbWhite = Mat("Art_CurbWhite", new Color(0.88f, 0.89f, 0.86f), 0.05f, 0.25f);
            Material barrier = Mat("Art_BarrierMetal", new Color(0.28f, 0.32f, 0.36f), 0.72f, 0.65f);
            Material dark = Mat("Art_DarkMetal", new Color(0.035f, 0.045f, 0.055f), 0.75f, 0.55f);
            Material glass = Mat("Art_GlassBlue", new Color(0.035f, 0.13f, 0.19f), 0.82f, 0.82f);
            Material light = Mat("Art_Light", new Color(0.85f, 0.93f, 1f), 0.1f, 0.2f);
            light.EnableKeyword("_EMISSION");
            light.SetColor("_EmissionColor", new Color(0.65f, 0.82f, 1f) * 2.2f);
            Material grandstand = Mat("Art_Grandstand", new Color(0.16f, 0.19f, 0.23f), 0.3f, 0.4f);
            Material accent = Mat("Art_UndergroundAccent", new Color(0.04f, 0.58f, 0.78f), 0.55f, 0.55f);
            Material tire = Mat("Art_TireRubber", new Color(0.018f, 0.02f, 0.024f), 0f, 0.2f);

            // Broad infield/outfield gives the circuit a deliberate, finished footprint.
            GameObject turf = MakeCube(root.transform, "Circuit Turf", new Vector3(0f, -0.05f, 0f),
                new Vector3(420f, 0.5f, 270f), grass);
            turf.AddComponent<BoxCollider>();

            BuildCurbs(root.transform, curbRed, curbWhite);
            BuildGuardrails(root.transform, barrier, dark);
            BuildFloodlights(root.transform, dark, light);
            BuildGrandstand(root.transform, grandstand, accent, dark);
            BuildPitComplex(root.transform, grandstand, dark, accent, glass);
            BuildStartFinish(root.transform, dark, accent, light);
            BuildRaceGates(root.transform, accent);
            BuildRaceHud(root.transform);
            BuildTireStacks(root.transform, tire);
            DetailPlayerCar(glass, dark, accent, light, tire);

            RenderSettings.fog = true;
            RenderSettings.fogColor = new Color(0.43f, 0.49f, 0.55f);
            RenderSettings.fogMode = FogMode.Linear;
            RenderSettings.fogStartDistance = 190f;
            RenderSettings.fogEndDistance = 470f;
            RenderSettings.ambientMode = AmbientMode.Trilight;
            RenderSettings.ambientSkyColor = new Color(0.42f, 0.49f, 0.58f);
            RenderSettings.ambientEquatorColor = new Color(0.24f, 0.27f, 0.25f);
            RenderSettings.ambientGroundColor = new Color(0.12f, 0.14f, 0.12f);

            Light sun = Object.FindObjectOfType<Light>();
            if (sun != null && sun.type == LightType.Directional)
            {
                sun.intensity = 1.35f;
                sun.color = new Color(1f, 0.94f, 0.84f);
                sun.shadows = LightShadows.Soft;
                sun.shadowStrength = 0.82f;
            }

            AssetDatabase.SaveAssets();
            EditorSceneManagerMarkDirty();
            Debug.Log("UNDERGROUND: Circuit art pass applied. Inspect the scene and validate in Play Mode.");
        }

        private static void BuildCurbs(Transform root, Material red, Material white)
        {
            int index = 0;
            ForEachPathPoint((p, tangent, side) =>
            {
                for (int s = -1; s <= 1; s += 2)
                {
                    Vector3 pos = p + side * (6.65f * s) + Vector3.up * 0.10f;
                    MakeCube(root, "Kerb " + index++, pos, new Vector3(0.72f, 0.18f, 1.65f),
                        ((index / 2) % 2 == 0) ? red : white, Quaternion.LookRotation(tangent, Vector3.up));
                }
            }, 2.2f);
        }

        private static void BuildGuardrails(Transform root, Material metal, Material dark)
        {
            int index = 0;
            ForEachPathPoint((p, tangent, side) =>
            {
                for (int s = -1; s <= 1; s += 2)
                {
                    Vector3 center = p + side * (9.1f * s);
                    center.y = 0.86f;
                    GameObject barrierSegment = MakeCube(root, "Safety barrier " + index++, center,
                        new Vector3(0.32f, 0.9f, 4.4f), metal, Quaternion.LookRotation(tangent, Vector3.up));
                    barrierSegment.AddComponent<BoxCollider>();
                    Vector3 rail = center + Vector3.up * 0.36f;
                    MakeCube(root, "Barrier top rail", rail, new Vector3(0.38f, 0.09f, 4.4f),
                        dark, Quaternion.LookRotation(tangent, Vector3.up));
                }
            }, 4.2f);
        }

        private static void BuildFloodlights(Transform root, Material metal, Material emissive)
        {
            int i = 0;
            ForEachPathPoint((p, tangent, side) =>
            {
                if (i++ % 7 != 0) return;
                for (int s = -1; s <= 1; s += 2)
                {
                    Vector3 basePos = p + side * (15f * s);
                    MakeCylinder(root, "Floodlight mast", basePos + Vector3.up * 6f,
                        0.16f, 12f, metal);
                    Vector3 head = basePos + Vector3.up * 12f + tangent * 0.8f;
                    MakeCube(root, "Floodlight head", head, new Vector3(1.4f, 0.35f, 0.7f),
                        emissive, Quaternion.LookRotation(tangent, Vector3.up));
                    var lamp = new GameObject("Floodlight");
                    lamp.transform.SetParent(root, true);
                    lamp.transform.position = head;
                    Light l = lamp.AddComponent<Light>();
                    l.type = LightType.Spot;
                    l.range = 48f;
                    l.spotAngle = 78f;
                    l.intensity = 0f; // daytime-safe; enable for night lighting profile.
                    l.color = new Color(0.72f, 0.84f, 1f);
                }
            }, 11f);
        }

        private static void BuildGrandstand(Transform root, Material seats, Material accent, Material dark)
        {
            // Spectator stand behind the upper straight, safely outside the guardrail.
            Vector3 center = new Vector3(0f, 0f, 67f);
            MakeCube(root, "Grandstand lower structure", center + Vector3.up * 1.1f,
                new Vector3(82f, 2.2f, 13f), seats);
            for (int row = 0; row < 6; row++)
            {
                float z = 61f + row * 2.15f;
                float y = 2.3f + row * 0.72f;
                MakeCube(root, "Grandstand seating tier " + row,
                    new Vector3(0f, y, z), new Vector3(82f, 0.38f, 2.35f),
                    (row % 2 == 0) ? accent : dark);
            }
            MakeCube(root, "Grandstand roof", new Vector3(0f, 7.2f, 67f),
                new Vector3(86f, 0.65f, 15f), dark);
            for (int x = -38; x <= 38; x += 19)
                MakeCube(root, "Stand support", new Vector3(x, 4.3f, 73f),
                    new Vector3(0.65f, 6f, 0.65f), dark);
        }

        private static void BuildPitComplex(Transform root, Material wall, Material dark,
            Material accent, Material glass)
        {
            // Pits run alongside the lower straight, beyond the external safety zone.
            MakeCube(root, "Pit building", new Vector3(0f, 2.1f, -73f),
                new Vector3(92f, 4.2f, 17f), wall);
            MakeCube(root, "Pit roof fascia", new Vector3(0f, 4.35f, -73f),
                new Vector3(94f, 0.65f, 18.5f), dark);
            for (int x = -40; x <= 40; x += 10)
            {
                MakeCube(root, "Garage opening", new Vector3(x, 1.45f, -64.35f),
                    new Vector3(7.8f, 2.7f, 0.12f), glass);
                MakeCube(root, "Garage sign", new Vector3(x, 3.25f, -64.2f),
                    new Vector3(7.8f, 0.45f, 0.22f), accent);
            }
            MakeCube(root, "Pit lane divider", new Vector3(0f, 0.28f, -59.5f),
                new Vector3(90f, 0.12f, 0.28f), accent);
        }

        private static void BuildStartFinish(Transform root, Material dark, Material accent, Material light)
        {
            MakeCube(root, "Start gantry top", new Vector3(0f, 8f, -39f),
                new Vector3(0.9f, 0.8f, 18f), dark);
            MakeCube(root, "Start gantry banner", new Vector3(0f, 8.1f, -39f),
                new Vector3(0.25f, 0.5f, 17f), accent);
            for (int z = -7; z <= 7; z += 2)
                MakeCube(root, "Start light", new Vector3(0f, 7.3f, -39f + z),
                    new Vector3(0.18f, 0.22f, 0.9f), light);
        }

        private static void BuildTireStacks(Transform root, Material tire)
        {
            int group = 0;
            ForEachPathPoint((p, tangent, side) =>
            {
                if (group++ % 13 != 0) return;
                for (int s = -1; s <= 1; s += 2)
                {
                    Vector3 pos = p + side * (10.7f * s);
                    for (int y = 0; y < 3; y++)
                    {
                        var obj = GameObject.CreatePrimitive(PrimitiveType.Cylinder);
                        obj.name = "Safety tire stack";
                        obj.transform.SetParent(root, true);
                        obj.transform.position = pos + Vector3.up * (0.42f + y * 0.78f);
                        obj.transform.rotation = Quaternion.Euler(90f, 0f, 0f);
                        obj.transform.localScale = new Vector3(0.78f, 0.38f, 0.78f);
                        obj.GetComponent<Renderer>().sharedMaterial = tire;
                        Object.DestroyImmediate(obj.GetComponent<Collider>());
                    }
                }
            }, 13f);
        }


        private static void BuildRaceGates(Transform root, Material accent)
        {
            var managerObject = new GameObject("Race Progression");
            managerObject.transform.SetParent(root, false);
            var manager = managerObject.AddComponent<RaceProgression>();
            var player = Object.FindObjectOfType<Underground.Vehicle.VehicleController>();
            var managerSerialized = new SerializedObject(manager);
            managerSerialized.FindProperty("player").objectReferenceValue = player;
            managerSerialized.FindProperty("totalLaps").intValue = 3;
            managerSerialized.ApplyModifiedPropertiesWithoutUndo();

            Vector3[] positions =
            {
                new Vector3(0f, 1.5f, -48f),
                new Vector3(125.5f, 1.5f, 0f),
                new Vector3(0f, 1.5f, 48f),
                new Vector3(-125.5f, 1.5f, 0f)
            };
            Vector3[] directions = { Vector3.right, Vector3.forward, Vector3.left, Vector3.back };
            for (int i = 0; i < positions.Length; i++)
            {
                var gate = new GameObject(i == 0 ? "Start Finish Trigger" : "Checkpoint " + i);
                gate.transform.SetParent(root, false);
                gate.transform.position = positions[i];
                gate.transform.rotation = Quaternion.LookRotation(directions[i], Vector3.up);
                var box = gate.AddComponent<BoxCollider>();
                box.isTrigger = true;
                box.size = new Vector3(14f, 4f, 2f);
                gate.AddComponent<RaceCheckpointGate>().Configure(manager, i);
            }
        }

        private static void BuildRaceHud(Transform root)
        {
            var canvasObject = new GameObject("Race HUD", typeof(RectTransform), typeof(Canvas),
                typeof(CanvasScaler), typeof(GraphicRaycaster));
            canvasObject.transform.SetParent(root, false);
            Canvas canvas = canvasObject.GetComponent<Canvas>();
            canvas.renderMode = RenderMode.ScreenSpaceOverlay;
            var scaler = canvasObject.GetComponent<CanvasScaler>();
            scaler.uiScaleMode = CanvasScaler.ScaleMode.ScaleWithScreenSize;
            scaler.referenceResolution = new Vector2(1920f, 1080f);
            scaler.matchWidthOrHeight = 0.5f;

            var textObject = new GameObject("Race Telemetry", typeof(RectTransform), typeof(Text), typeof(Outline));
            textObject.transform.SetParent(canvasObject.transform, false);
            RectTransform rect = textObject.GetComponent<RectTransform>();
            rect.anchorMin = new Vector2(0f, 1f);
            rect.anchorMax = new Vector2(0f, 1f);
            rect.pivot = new Vector2(0f, 1f);
            rect.anchoredPosition = new Vector2(42f, -38f);
            rect.sizeDelta = new Vector2(460f, 230f);
            Text text = textObject.GetComponent<Text>();
            text.font = Resources.GetBuiltinResource<Font>("Arial.ttf");
            text.fontSize = 31;
            text.lineSpacing = 1.15f;
            text.color = Color.white;
            text.alignment = TextAnchor.UpperLeft;
            text.horizontalOverflow = HorizontalWrapMode.Overflow;
            text.verticalOverflow = VerticalWrapMode.Overflow;
            text.text = "UNDERGROUND  /  READY\nLAP  1 / 3\nTIME  00:00.000\nBEST  --:--.---\n0 KM/H";
            Outline outline = textObject.GetComponent<Outline>();
            outline.effectColor = new Color(0f, 0f, 0f, 0.85f);
            outline.effectDistance = new Vector2(2f, -2f);

            var manager = Object.FindObjectOfType<RaceProgression>();
            if (manager != null)
            {
                var serialized = new SerializedObject(manager);
                serialized.FindProperty("hudText").objectReferenceValue = text;
                serialized.ApplyModifiedPropertiesWithoutUndo();
            }
        }
\n        private static void DetailPlayerCar(Material glass, Material dark, Material accent,
            Material lights, Material tire)
        {
            var car = Object.FindObjectOfType<Underground.Vehicle.VehicleController>();
            if (car == null) return;
            Transform root = car.transform;
            Transform old = root.Find("UNDERGROUND Visual Upgrade");
            if (old != null) Object.DestroyImmediate(old.gameObject);
            var details = new GameObject("UNDERGROUND Visual Upgrade");
            details.transform.SetParent(root, false);

            MakeCube(details.transform, "Front splitter", new Vector3(0f, -0.05f, 2.05f),
                new Vector3(1.95f, 0.1f, 0.42f), dark);
            MakeCube(details.transform, "Rear diffuser", new Vector3(0f, -0.12f, -2.05f),
                new Vector3(1.85f, 0.16f, 0.38f), dark);
            MakeCube(details.transform, "Windshield", new Vector3(0f, 0.53f, 0.55f),
                new Vector3(1.34f, 0.48f, 0.92f), glass, Quaternion.Euler(-18f, 0f, 0f));
            MakeCube(details.transform, "Rear window", new Vector3(0f, 0.54f, -0.85f),
                new Vector3(1.28f, 0.42f, 0.7f), glass, Quaternion.Euler(18f, 0f, 0f));
            MakeCube(details.transform, "Roof accent", new Vector3(0f, 0.79f, -0.12f),
                new Vector3(1.2f, 0.07f, 0.78f), accent);
            MakeCube(details.transform, "Rear wing", new Vector3(0f, 0.68f, -2.12f),
                new Vector3(1.95f, 0.12f, 0.42f), dark);
            for (int s = -1; s <= 1; s += 2)
            {
                MakeCube(details.transform, "Wing support", new Vector3(0.48f * s, 0.45f, -1.92f),
                    new Vector3(0.08f, 0.42f, 0.12f), dark);
                MakeCube(details.transform, "Headlight", new Vector3(0.59f * s, 0.18f, 2.04f),
                    new Vector3(0.42f, 0.13f, 0.07f), lights);
                MakeCube(details.transform, "Tail light", new Vector3(0.62f * s, 0.2f, -2.04f),
                    new Vector3(0.4f, 0.12f, 0.07f), lights);
                MakeCube(details.transform, "Side skirt", new Vector3(0.91f * s, -0.12f, 0f),
                    new Vector3(0.12f, 0.18f, 2.8f), dark);
                for (int axle = -1; axle <= 1; axle += 2)
                {
                    MakeCylinder(details.transform, "Alloy wheel", new Vector3(0.86f * s, -0.2f, 1.27f * axle),
                        0.22f, 0.09f, accent, Quaternion.Euler(0f, 0f, 90f));
                }
            }
        }

        private static void ForEachPathPoint(System.Action<Vector3, Vector3, Vector3> action, float spacing)
        {
            const float straight = 155f;
            const float radius = 48f;
            float half = straight * 0.5f;
            float perimeter = straight * 2f + Mathf.PI * radius * 2f;
            int count = Mathf.CeilToInt(perimeter / spacing);
            for (int i = 0; i < count; i++)
            {
                float d = perimeter * i / count;
                Vector3 p, tangent;
                if (d < straight)
                {
                    float x = -half + d;
                    p = new Vector3(x, 0.25f, -radius);
                    tangent = Vector3.right;
                }
                else if ((d -= straight) < Mathf.PI * radius)
                {
                    float a = -Mathf.PI * 0.5f + d / radius;
                    p = new Vector3(half + Mathf.Cos(a) * radius, 0.25f, Mathf.Sin(a) * radius);
                    tangent = new Vector3(-Mathf.Sin(a), 0f, Mathf.Cos(a));
                }
                else if ((d -= Mathf.PI * radius) < straight)
                {
                    float x = half - d;
                    p = new Vector3(x, 0.25f, radius);
                    tangent = Vector3.left;
                }
                else
                {
                    d -= straight;
                    float a = Mathf.PI * 0.5f + d / radius;
                    p = new Vector3(-half + Mathf.Cos(a) * radius, 0.25f, Mathf.Sin(a) * radius);
                    tangent = new Vector3(-Mathf.Sin(a), 0f, Mathf.Cos(a));
                }
                action(p, tangent.normalized, Vector3.Cross(tangent, Vector3.up).normalized);
            }
        }

        private static GameObject MakeCube(Transform parent, string name, Vector3 position,
            Vector3 scale, Material material, Quaternion? rotation = null)
        {
            var obj = GameObject.CreatePrimitive(PrimitiveType.Cube);
            obj.name = name;
            obj.transform.SetParent(parent, true);
            obj.transform.position = position;
            obj.transform.localScale = scale;
            if (rotation.HasValue) obj.transform.rotation = rotation.Value;
            obj.GetComponent<Renderer>().sharedMaterial = material;
            Collider primitiveCollider = obj.GetComponent<Collider>();
            if (primitiveCollider != null) Object.DestroyImmediate(primitiveCollider);
            return obj;
        }

        private static GameObject MakeCylinder(Transform parent, string name, Vector3 position,
            float radius, float height, Material material, Quaternion? rotation = null)
        {
            var obj = GameObject.CreatePrimitive(PrimitiveType.Cylinder);
            obj.name = name;
            obj.transform.SetParent(parent, true);
            obj.transform.position = position;
            obj.transform.localScale = new Vector3(radius * 2f, height * 0.5f, radius * 2f);
            if (rotation.HasValue) obj.transform.rotation = rotation.Value;
            obj.GetComponent<Renderer>().sharedMaterial = material;
            return obj;
        }

        private static Material Mat(string name, Color color, float metallic, float smoothness)
        {
            string path = "Assets/Materials/" + name + ".mat";
            Material material = AssetDatabase.LoadAssetAtPath<Material>(path);
            if (material == null)
            {
                Shader shader = Shader.Find("Universal Render Pipeline/Lit");
                if (shader == null) shader = Shader.Find("Standard");
                material = new Material(shader) { name = name };
                AssetDatabase.CreateAsset(material, path);
            }
            if (material.HasProperty("_BaseColor")) material.SetColor("_BaseColor", color);
            else material.color = color;
            if (material.HasProperty("_Metallic")) material.SetFloat("_Metallic", metallic);
            if (material.HasProperty("_Smoothness")) material.SetFloat("_Smoothness", smoothness);
            EditorUtility.SetDirty(material);
            return material;
        }

        private static void EditorSceneManagerMarkDirty()
        {
            if (UnityEditor.SceneManagement.EditorSceneManager.GetActiveScene().IsValid())
                UnityEditor.SceneManagement.EditorSceneManager.MarkSceneDirty(
                    UnityEditor.SceneManagement.EditorSceneManager.GetActiveScene());
        }
    }
}