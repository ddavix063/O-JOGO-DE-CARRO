using UnityEngine;

namespace Underground.CameraSystem
{
    [DisallowMultipleComponent]
    public sealed class VehicleChaseCamera : MonoBehaviour
    {
        [SerializeField] private Transform target;
        [SerializeField, Min(0.1f)] private float distance = 6.5f;
        [SerializeField, Min(0.1f)] private float height = 2.6f;
        [SerializeField, Min(0.1f)] private float positionSmoothTime = 0.12f;
        [SerializeField, Min(0.1f)] private float rotationSharpness = 8f;
        [SerializeField, Min(0f)] private float lookAhead = 3f;
        [SerializeField] private Vector3 targetOffset = new Vector3(0f, 1.1f, 0f);

        private Vector3 positionVelocity;

        public void SetTarget(Transform newTarget)
        {
            target = newTarget;
            positionVelocity = Vector3.zero;
            SnapBehindTarget();
        }

        private void LateUpdate()
        {
            if (target == null) return;

            Vector3 desiredPosition = target.position
                - target.forward * distance
                + Vector3.up * height;

            transform.position = Vector3.SmoothDamp(
                transform.position, desiredPosition, ref positionVelocity, positionSmoothTime);

            Vector3 lookPoint = target.position + targetOffset + target.forward * lookAhead;
            Vector3 direction = lookPoint - transform.position;
            if (direction.sqrMagnitude > 0.001f)
            {
                Quaternion desiredRotation = Quaternion.LookRotation(direction.normalized, Vector3.up);
                transform.rotation = Quaternion.Slerp(
                    transform.rotation, desiredRotation, 1f - Mathf.Exp(-rotationSharpness * Time.deltaTime));
            }
        }

        private void SnapBehindTarget()
        {
            if (target == null) return;
            transform.position = target.position - target.forward * distance + Vector3.up * height;
            transform.LookAt(target.position + targetOffset + target.forward * lookAhead);
        }
    }
}
