using UnityEngine;

namespace Underground.CameraSystem
{
    [DisallowMultipleComponent]
    [RequireComponent(typeof(Camera))]
    public sealed class VehicleChaseCamera : MonoBehaviour
    {
        [Header("Target")]
        [SerializeField] private Transform target;
        [SerializeField] private Vector3 targetOffset = new Vector3(0f, 1.1f, 0f);
        [SerializeField, Min(0f)] private float lookAhead = 3f;

        [Header("Follow")]
        [SerializeField, Min(0.1f)] private float distance = 6.5f;
        [SerializeField, Min(0.1f)] private float height = 2.6f;
        [SerializeField, Min(0.01f)] private float positionSmoothTime = 0.12f;
        [SerializeField, Min(0.1f)] private float rotationSharpness = 8f;

        [Header("Collision")]
        [SerializeField, Min(0.05f)] private float collisionRadius = 0.28f;
        [SerializeField, Min(0f)] private float collisionPadding = 0.12f;
        [SerializeField] private LayerMask collisionMask = ~0;

        [Header("Speed presentation")]
        [SerializeField, Min(0f)] private float maxSpeedForFovKph = 220f;
        [SerializeField, Range(40f, 90f)] private float baseFov = 60f;
        [SerializeField, Range(40f, 100f)] private float highSpeedFov = 74f;
        [SerializeField, Min(0.1f)] private float fovSmooth = 5f;

        private Camera attachedCamera;
        private Vector3 positionVelocity;
        private float currentDistance;

        private void Awake()
        {
            attachedCamera = GetComponent<Camera>();
            currentDistance = distance;
        }

        public void SetTarget(Transform newTarget)
        {
            target = newTarget;
            positionVelocity = Vector3.zero;
            SnapBehindTarget();
        }

        private void LateUpdate()
        {
            if (target == null) return;

            Vector3 focusPoint = target.position + targetOffset;
            Vector3 desiredPosition = target.position - target.forward * distance + Vector3.up * height;
            Vector3 toCamera = desiredPosition - focusPoint;
            float desiredDistance = toCamera.magnitude;

            if (desiredDistance > 0.001f &&
                Physics.SphereCast(focusPoint, collisionRadius, toCamera.normalized,
                    out RaycastHit hit, desiredDistance, collisionMask, QueryTriggerInteraction.Ignore))
            {
                desiredDistance = Mathf.Max(0.65f, hit.distance - collisionPadding);
                desiredPosition = focusPoint + toCamera.normalized * desiredDistance;
            }

            currentDistance = Mathf.Lerp(currentDistance, desiredDistance, 1f - Mathf.Exp(-12f * Time.deltaTime));
            Vector3 safePosition = focusPoint + toCamera.normalized * currentDistance;
            transform.position = Vector3.SmoothDamp(
                transform.position, safePosition, ref positionVelocity, positionSmoothTime);

            Vector3 lookPoint = focusPoint + target.forward * lookAhead;
            Vector3 direction = lookPoint - transform.position;
            if (direction.sqrMagnitude > 0.001f)
            {
                Quaternion desiredRotation = Quaternion.LookRotation(direction.normalized, Vector3.up);
                transform.rotation = Quaternion.Slerp(
                    transform.rotation, desiredRotation, 1f - Mathf.Exp(-rotationSharpness * Time.deltaTime));
            }

            if (attachedCamera != null && maxSpeedForFovKph > 0f)
            {
                float speed = target.TryGetComponent(out Underground.Vehicle.VehicleController vehicle)
                    ? vehicle.SpeedKph
                    : 0f;
                float targetFov = Mathf.Lerp(baseFov, highSpeedFov, Mathf.Clamp01(speed / maxSpeedForFovKph));
                attachedCamera.fieldOfView = Mathf.Lerp(
                    attachedCamera.fieldOfView, targetFov, 1f - Mathf.Exp(-fovSmooth * Time.deltaTime));
            }
        }

        private void SnapBehindTarget()
        {
            if (target == null) return;
            Vector3 focusPoint = target.position + targetOffset;
            transform.position = target.position - target.forward * distance + Vector3.up * height;
            currentDistance = Vector3.Distance(focusPoint, transform.position);
            transform.LookAt(focusPoint + target.forward * lookAhead);
        }
    }
}
