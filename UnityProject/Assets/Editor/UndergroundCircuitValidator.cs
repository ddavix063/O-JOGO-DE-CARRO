using UnityEditor;
using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEngine.EventSystems;
using Underground.Vehicle;
using Underground.World;
using Underground.Racing;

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
            if (vehicle == null)
            {
                Error("VehicleController not found.");
                errors++;
            }
            else
            {
                SerializedObject serialized = new SerializedObject(vehicle);
                SerializedProperty axles = serialized.FindProperty("axles");
                int wheels = 0;
                int motorAxles = 0;
                if (axles == null || axles.arraySize < 2)
                {
                    Error("At least two configured axles are required.");
                    errors++;
                }
                else
                {
                    for (int i = 0; i < axles.arraySize; i++)
                    {
                        SerializedProperty axle = axles.GetArrayElementAtIndex(i);
                        SerializedProperty left = axle.FindPropertyRelative("leftWheel");
                        SerializedProperty right = axle.FindPropertyRelative("rightWheel");
                        if (left != null && left.objectReferenceValue != null) wheels++;
                        if (right != null && right.objectReferenceValue != null) wheels++;
                        SerializedProperty motor = axle.FindPropertyRelative("motor");
                        if (motor != null && motor.boolValue) motorAxles++;
                    }

                    if (wheels != 4)
                    {
                        Error("Expected four assigned WheelColliders; found " + wheels + ".");
                        errors++;
                    }
                    else Debug.Log("PASS: four WheelColliders are assigned.");

                    if (motorAxles == 0)
                    {
                        Error("At least one axle must drive the vehicle.");
                        errors++;
                    }
                }

                SerializedProperty legacyInput = serialized.FindProperty("readLegacyInput");
                if (legacyInput != null && legacyInput.boolValue)
                {
                    Error("Disable VehicleController legacy input when using VehicleInputRouter.");
                    errors++;
                }
                else Debug.Log("PASS: single input writer configured.");

                if (vehicle.GetComponent<VehicleInputRouter>() == null)
                {
                    Error("VehicleInputRouter missing from player car.");
                    errors++;
                }
                else Debug.Log("PASS: input router exists.");

                if (vehicle.GetComponent<Rigidbody>() == null)
                {
                    Error("Player car Rigidbody missing.");
                    errors++;
                }
            }

            ProceduralCircuit circuit = Object.FindObjectOfType<ProceduralCircuit>();
            if (circuit == null)
            {
                Error("ProceduralCircuit missing.");
                errors++;
            }
            else
            {
                MeshCollider meshCollider = circuit.GetComponent<MeshCollider>();
                MeshFilter meshFilter = circuit.GetComponent<MeshFilter>();
                if (meshCollider == null || meshCollider.sharedMesh == null ||
                    meshFilter == null || meshFilter.sharedMesh == null)
                {
                    Error("Circuit render mesh or MeshCollider is missing.");
                    errors++;
                }
                else Debug.Log("PASS: circuit render and collision meshes exist.");
            }

            Camera mainCamera = Camera.main;
            if (mainCamera == null ||
                mainCamera.GetComponent<Underground.CameraSystem.VehicleChaseCamera>() == null)
            {
                Error("Main Camera or VehicleChaseCamera missing.");
                errors++;
            }
            else Debug.Log("PASS: chase camera exists.");

            RaceProgression race = Object.FindObjectOfType<RaceProgression>();
            if (race == null)
            {
                Error("RaceProgression missing.");
                errors++;
            }
            else Debug.Log("PASS: race timing system exists.");

            RaceCheckpointGate[] gates = Object.FindObjectsOfType<RaceCheckpointGate>();
            if (gates.Length != 4)
            {
                Error("Expected four ordered race gates; found " + gates.Length + ".");
                errors++;
            }
            else Debug.Log("PASS: four checkpoint gates exist.");

            if (Object.FindObjectOfType<EventSystem>() == null)
            {
                Warning("EventSystem missing; mobile touch controls will not receive pointer events.");
                warnings++;
            }
            else Debug.Log("PASS: EventSystem exists.");

            if (Object.FindObjectsOfType<VehicleTouchButton>().Length < 5)
            {
                Warning("Fewer than five mobile control buttons were found.");
                warnings++;
            }

            Debug.Log("UNDERGROUND validation finished for scene '" +
                SceneManager.GetActiveScene().name + "'. Errors: " + errors +
                " | Warnings: " + warnings +
                ". This static check does not replace Play Mode or device testing.");
        }

        private static void Error(string message)
        {
            Debug.LogError("UNDERGROUND VALIDATION: " + message);
        }

        private static void Warning(string message)
        {
            Debug.LogWarning("UNDERGROUND VALIDATION: " + message);
        }
    }
}