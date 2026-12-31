using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEngine.EventSystems;
using Underground.Vehicle;
using Underground.World;\nusing Underground.Racing;

namespace Underground.EditorTools
{
    public static class UndergroundCircuitValidator
    {
        [MenuItem("UNDERGROUND/Validate Current Circuit Scene")]
        public static void Validate()
        {
            int errors = 0;
            int warnings = 0;
            VehicleController vehicle = Object.FindObjectOfType<VehicleController>();
            if (vehicle == null) { Error("VehicleController not found."); errors++; }
            else
            {
                var serialized = new SerializedObject(vehicle);
                SerializedProperty axles = serialized.FindProperty("axles");
                if (axles == null || axles.arraySize < 2) { Error("At least two configured axles are required."); errors++; }
                else
                {
                    int wheels = 0;
                    for (int i = 0; i < axles.arraySize; i++)
                    {
                        SerializedProperty axle = axles.GetArrayElementAtIndex(i);
                        if (axle.FindPropertyRelative("leftWheel").objectReferenceValue != null) wheels++;
                        if (axle.FindPropertyRelative("rightWheel").objectReferenceValue != null) wheels++;
                    }
                    if (wheels != 4) { Error("Expected four assigned WheelColliders; found " + wheels + "."); errors++; }
                    else Debug.Log("PASS: four WheelColliders are assigned.");
                }

                if (serialized.FindProperty("readLegacyInput").boolValue)
                {
                    Error("Disable VehicleController legacy input when using VehicleInputRouter.");
                    errors++;
                }
                else Debug.Log("PASS: single input writer configured.");
            }

            if (vehicle != null && vehicle.GetComponent<VehicleInputRouter>() == null)
            {
                Error("VehicleInputRouter missing from player car.");
                errors++;
            }

            ProceduralCircuit circuit = Object.FindObjectOfType<ProceduralCircuit>();
            if (circuit == null) { Error("ProceduralCircuit missing."); errors++; }
            else
            {
                MeshCollider meshCollider = circuit.GetComponent<MeshCollider>();
                if (meshCollider == null || meshCollider.sharedMesh == null)
                {
                    Error("Circuit MeshCollider has no generated mesh.");
                    errors++;
                }
                else Debug.Log("PASS: circuit mesh and collision mesh exist.");
            }

            if (Camera.main == null || Camera.main.GetComponent<Underground.CameraSystem.VehicleChaseCamera>() == null)
            {
                Error("Main Camera or VehicleChaseCamera missing.");
                errors++;
            }
            else Debug.Log("PASS: chase camera exists.");

            RaceProgression race = Object.FindObjectOfType<RaceProgression>();\n            if (race == null) { Error("RaceProgression missing."); errors++; }\n            else Debug.Log("PASS: race timing system exists.");\n\n            RaceCheckpointGate[] gates = Object.FindObjectsOfType<RaceCheckpointGate>();\n            if (gates.Length != 4) { Error("Expected four ordered race gates; found " + gates.Length + "."); errors++; }\n            else Debug.Log("PASS: four checkpoint gates exist.");\n\n            if (Object.FindObjectOfType<EventSystem>() == null)
            {
                Warning("EventSystem missing; mobile touch controls will not receive pointer events.");
                warnings++;
            }
            else Debug.Log("PASS: EventSystem exists.");

            Debug.Log("UNDERGROUND validation finished for scene '" + SceneManager.GetActiveScene().name +
                "'. Errors: " + errors + " | Warnings: " + warnings +
                ". This static check does not replace Play Mode or device testing.");
        }

        private static void Error(string message) => Debug.LogError("UNDERGROUND VALIDATION: " + message);
        private static void Warning(string message) => Debug.LogWarning("UNDERGROUND VALIDATION: " + message);
    }
}