using UnityEngine;

namespace Underground.World
{
    [RequireComponent(typeof(MeshFilter), typeof(MeshRenderer), typeof(MeshCollider))]
    public sealed class ProceduralCircuit : MonoBehaviour
    {
        [Header("Oval circuit dimensions")]
        [SerializeField, Min(30f)] private float straightLength = 150f;
        [SerializeField, Min(20f)] private float endRadius = 48f;
        [SerializeField, Min(6f)] private float roadWidth = 12f;
        [SerializeField, Range(32, 256)] private int curveSegments = 48;
        [SerializeField] private float roadThickness = 0.25f;

        public void Build()
        {
            int half = Mathf.Max(16, curveSegments);
            int count = half * 2 + 2;
            float halfStraight = straightLength * 0.5f;
            var center = new Vector3[count];
            for (int i = 0; i < count; i++)
            {
                float t = (float)i / count * Mathf.PI * 2f;
                float x = Mathf.Cos(t) * (halfStraight + endRadius);
                float z = Mathf.Sin(t) * endRadius;
                center[i] = new Vector3(x, 0f, z);
            }

            var vertices = new Vector3[count * 2];
            var uv = new Vector2[vertices.Length];
            var triangles = new int[count * 6];
            for (int i = 0; i < count; i++)
            {
                Vector3 tangent = (center[(i + 1) % count] - center[(i - 1 + count) % count]).normalized;
                Vector3 side = Vector3.Cross(tangent, Vector3.up).normalized;
                vertices[i * 2] = center[i] - side * roadWidth * 0.5f;
                vertices[i * 2 + 1] = center[i] + side * roadWidth * 0.5f;
                uv[i * 2] = new Vector2(0f, (float)i / count * 8f);
                uv[i * 2 + 1] = new Vector2(1f, (float)i / count * 8f);

                int next = (i + 1) % count;
                int ti = i * 6;
                triangles[ti] = i * 2;
                triangles[ti + 1] = next * 2 + 1;
                triangles[ti + 2] = i * 2 + 1;
                triangles[ti + 3] = i * 2;
                triangles[ti + 4] = next * 2;
                triangles[ti + 5] = next * 2 + 1;
            }

            var mesh = new Mesh { name = "UNDERGROUND_AsphaltCircuit" };
            mesh.indexFormat = vertices.Length > 65535
                ? UnityEngine.Rendering.IndexFormat.UInt32
                : UnityEngine.Rendering.IndexFormat.UInt16;
            mesh.vertices = vertices;
            mesh.uv = uv;
            mesh.triangles = triangles;
            mesh.RecalculateNormals();
            mesh.RecalculateBounds();

            MeshFilter filter = GetComponent<MeshFilter>();
            MeshCollider collider = GetComponent<MeshCollider>();
            if (filter.sharedMesh != null) DestroyImmediate(filter.sharedMesh);
            filter.sharedMesh = mesh;
            collider.sharedMesh = null;
            collider.sharedMesh = mesh;
            transform.position = new Vector3(0f, roadThickness, 0f);
        }
    }
}