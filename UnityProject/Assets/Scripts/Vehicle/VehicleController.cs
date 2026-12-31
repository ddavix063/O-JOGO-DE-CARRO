using System.Collections.Generic;
using UnityEngine;

namespace Underground.Vehicle
{
    [RequireComponent(typeof(Rigidbody))]
    public sealed class VehicleController : MonoBehaviour
    {
        [Header("Axles")]
        [SerializeField] private List<VehicleAxle> axles = new List<VehicleAxle>();

        [Header("Powertrain")]
        [SerializeField, Min(0f)] private float peakTorque = 520f;
        [SerializeField, Min(1f)] private float maxSpeedKph = 220f;
        [SerializeField, Range(0f, 1f)] private float frontDriveShare = 0.5f;
        [SerializeField] private AnimationCurve torqueBySpeed = AnimationCurve.EaseInOut(0f, 1f, 1f, 0.25f);

        [Header("Handling")]
        [SerializeField, Min(0f)] private float maxSteerAngle = 31f;
        [SerializeField, Min(0f)] private float brakeTorque = 3200f;
        [SerializeField, Min(0f)] private float handbrakeTorque = 5200f;
        [SerializeField, Min(0f)] private float downforce = 65f;
        [SerializeField] private Vector3 centerOfMassOffset = new Vector3(0f, -0.42f, 0.05f);
        [SerializeField, Min(0f)] private float antiRollForce = 6500f;

        [Header("Input")]
        [SerializeField] private bool readLegacyInput = true;

        private Rigidbody body;
        private float throttle;
        private float steering;
        private bool braking;
        private bool handbraking;

        public float SpeedKph => body == null ? 0f : body.velocity.magnitude * 3.6f;
        public float Throttle => throttle;
        public float Steering => steering;

        private void Awake()
        {
            body = GetComponent<Rigidbody>();
            body.centerOfMass += centerOfMassOffset;
            body.interpolation = RigidbodyInterpolation.Interpolate;
            body.collisionDetectionMode = CollisionDetectionMode.ContinuousDynamic;
        }

        private void Update()
        {
            if (!readLegacyInput) return;

            SetDriverInput(
                Input.GetAxisRaw("Vertical"),
                Input.GetAxisRaw("Horizontal"),
                Input.GetKey(KeyCode.Space),
                Input.GetKey(KeyCode.LeftShift) || Input.GetKey(KeyCode.RightShift));
        }

        public void SetDriverInput(float acceleration, float turn, bool brake, bool handbrake)
        {
            throttle = Mathf.Clamp(acceleration, -1f, 1f);
            steering = Mathf.Clamp(turn, -1f, 1f);
            braking = brake;
            handbraking = handbrake;
        }

        private void FixedUpdate()
        {
            if (body == null || axles.Count == 0) return;

            ApplyDownforce();
            ApplyAntiRoll();
            ApplyAxleForces();
        }

        private void ApplyDownforce()
        {
            body.AddForce(-transform.up * downforce * body.velocity.magnitude, ForceMode.Force);
        }

        private void ApplyAxleForces()
        {
            int motorAxles = 0;
            for (int i = 0; i < axles.Count; i++)
                if (axles[i] != null && axles[i].motor) motorAxles++;

            float speedFactor = Mathf.Clamp01(SpeedKph / maxSpeedKph);
            float torqueFactor = Mathf.Max(0.08f, torqueBySpeed.Evaluate(speedFactor));
            float totalDriveTorque = peakTorque * throttle * torqueFactor;
            float totalBrake = braking ? brakeTorque : (throttle < -0.05f ? brakeTorque * 0.35f : 0f);

            for (int i = 0; i < axles.Count; i++)
            {
                VehicleAxle axle = axles[i];
                if (axle == null) continue;

                float steerAngle = axle.steering ? steering * maxSteerAngle : 0f;
                float axleTorque = axle.motor && motorAxles > 0 ? totalDriveTorque / motorAxles : 0f;
                float axleBrake = axle.handbrake && handbraking ? handbrakeTorque : totalBrake;

                ApplyWheel(axle.leftWheel, steerAngle, axleTorque * 0.5f, axleBrake);
                ApplyWheel(axle.rightWheel, steerAngle, axleTorque * 0.5f, axleBrake);
                SyncWheel(axle.leftWheel, axle.leftVisual);
                SyncWheel(axle.rightWheel, axle.rightVisual);
            }

            if (SpeedKph >= maxSpeedKph && throttle > 0f)
                body.AddForce(-transform.forward * (throttle * 120f), ForceMode.Force);
        }

        private static void ApplyWheel(WheelCollider wheel, float steerAngle, float motorTorque, float brake)
        {
            if (wheel == null) return;
            wheel.steerAngle = steerAngle;
            wheel.motorTorque = motorTorque;
            wheel.brakeTorque = brake;
        }

        private static void SyncWheel(WheelCollider wheel, Transform visual)
        {
            if (wheel == null || visual == null) return;
            wheel.GetWorldPose(out Vector3 position, out Quaternion rotation);
            visual.SetPositionAndRotation(position, rotation);
        }

        private void ApplyAntiRoll()
        {
            for (int i = 0; i < axles.Count; i++)
            {
                VehicleAxle axle = axles[i];
                if (axle == null || axle.leftWheel == null || axle.rightWheel == null) continue;

                float leftTravel = GetSuspensionTravel(axle.leftWheel);
                float rightTravel = GetSuspensionTravel(axle.rightWheel);
                float force = (leftTravel - rightTravel) * antiRollForce;

                if (axle.leftWheel.GetGroundHit(out WheelHit leftHit))
                    body.AddForceAtPosition(axle.leftWheel.transform.up * -force, leftHit.point);
                if (axle.rightWheel.GetGroundHit(out WheelHit rightHit))
                    body.AddForceAtPosition(axle.rightWheel.transform.up * force, rightHit.point);
            }
        }

        private static float GetSuspensionTravel(WheelCollider wheel)
        {
            return wheel.GetGroundHit(out WheelHit hit)
                ? (-wheel.transform.InverseTransformPoint(hit.point).y - wheel.radius) / wheel.suspensionDistance
                : 1f;
        }
    }
}
