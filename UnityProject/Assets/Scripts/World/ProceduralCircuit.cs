using UnityEngine;

namespace Underground.World
{
    [RequireComponent(typeof(MeshFilter), typeof(MeshRenderer), typeof(MeshCollider))]
    public sealed class ProceduralCircuit : MonoBehaviour
    {
        [Header("Stadium circuit dimensions")]
        [SerializeField, Min(30f)] private float straightLength = 155f;
        [SerializeField, Min(20f)] private float endRadius = 48f;
        [SerializeField, Min(6f)] private float roadWidth = 13f;
        [SerializeField, Range(8, 96)] private int straightSegments = 40;
        [SerializeField, Range(16, 128)] private int curveSegments = 48;
        [SerializeField, Min(0.01f)] private float roadThickness = 0.25f;
        [SerializeField] private Material edgeLineMaterial;

        public void Build()
        {
            int count = straightSegments * 2 + curveSegments * 2;
            float half = straightLength * 0.5f;
            var center = new Vector3[count];
            int index = 0;

            // Lower straight: travel from left to right.
            for (int i = 0; i < straightSegments; i++)
            {
                float x = -half + straightLength * i / straightSegments;
                center[index++] = new Vector3(x, 0f, -endRadius);
            }

            // Right 180-degree end.
            for (int i = 0; i < curveSegments; i++)
            {
                float angle = Mathf.Lerp(-90f, 90f, (float)i / curveSegments) * Mathf.Deg2Rad;
                center[index++] = new Vector3(half + Mathf.Cos(angle) * endRadius, 0f,
                    Mathf.Sin(angle) * endRadius);
            }

            // Upper straight: travel from right to left.
            for (int i = 0; i < straightSegments; i++)
            {
                float x = half - straightLength * i / straightSegments;
                center[index++] = new Vector3(x, 0f, endRadius);
            }

            // Left 180-degree end.
            for (int i = 0; i < curveSegments; i++)
            {
                float angle = Mathf.Lerp(90f, 270f, (float)i / curveSegments) * Mathf.Deg2Rad;
                center[index++] = new Vector3(-half + Mathf.Cos(angle) * endRadius, 0f,
                    Mathf.Sin(angle) * endRadius);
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
                uv[i * 2] = new Vector2(0f, (float)i / count * 12f);
                uv[i * 2 + 1] = new Vector2(1f, (float)i / count * 12f);

                int next = (i + 1) % count;
                int ti = i * 6;
                triangles[ti] = i * 2;
                triangles[ti + 1] = i * 2 + 1;
                triangles[ti + 2] = next * 2 + 1;
                triangles[ti + 3] = i * 2;
                triangles[ti + 4] = next * 2 + 1;
                triangles[ti + 5] = next * 2;
            }

            var mesh = new Mesh { name = "UNDERGROUND_StadiumCircuit" };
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
            BuildEdgeLines(center);
        }

        private void BuildEdgeLines(Vector3[] center)
        {
            CreateEdgeLine("Left Road Edge", center, -1f);
            CreateEdgeLine("Right Road Edge", center, 1f);
        }

        private void CreateEdgeLine(string objectName, Vector3[] center, float sideSign)
        {
            Transform existing = transform.Find(objectName);
            if (existing != null) DestroyImmediate(existing.gameObject);
            var lineObject = new GameObject(objectName);
            lineObject.transform.SetParent(transform, false);
            var line = lineObject.AddComponent<LineRenderer>();
            line.useWorldSpace = false;
            line.loop = true;
            line.positionCount = center.Length;
            line.widthMultiplier = 0.16f;
            line.numCapVertices = 2;
            line.numCornerVertices = 2;
            line.sharedMaterial = edgeLineMaterial;
            for (int i = 0; i < center.Length; i++)
            {
                Vector3 tangent = (center[(i + 1) % center.Length] -
                    center[(i - 1 + center.Length) % center.Length]).normalized;
                Vector3 side = Vector3.Cross(tangent, Vector3.up).normalized;
                line.SetPosition(i, center[i] + side * (roadWidth * 0.5f - 0.12f) * sideSign
                    + Vector3.up * 0.025f);
            }
        }
    }
}