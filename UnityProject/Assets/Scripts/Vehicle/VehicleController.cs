using System.Collections.Generic;
using UnityEngine;

namespace Underground.Vehicle
{
    [RequireComponent(typeof(Rigidbody))]
    [DisallowMultipleComponent]
    public sealed class VehicleController : MonoBehaviour
    {
        [Header("Axles")]
        [SerializeField] private List<VehicleAxle> axles = new List<VehicleAxle>();

        [Header("Powertrain")]
        [SerializeField, Min(0f)] private float peakTorque = 520f;
        [SerializeField, Min(1f)] private float maxSpeedKph = 220f;
        [SerializeField] private AnimationCurve torqueBySpeed = AnimationCurve.EaseInOut(0f, 1f, 1f, 0.25f);
        [SerializeField, Range(0.05f, 1f)] private float reverseTorqueMultiplier = 0.58f;
        [SerializeField, Min(0f)] private float rollingResistance = 18f;

        [Header("Handling")]
        [SerializeField, Min(0f)] private float maxSteerAngle = 31f;
        [SerializeField, Min(0f)] private float brakeTorque = 3200f;
        [SerializeField, Min(0f)] private float handbrakeTorque = 5200f;
        [SerializeField, Min(0f)] private float downforce = 65f;
        [SerializeField] private Vector3 centerOfMassOffset = new Vector3(0f, -0.42f, 0.05f);
        [SerializeField, Min(0f)] private float antiRollForce = 6500f;
        [SerializeField, Min(0.1f)] private float steeringFadeSpeedKph = 150f;
        [SerializeField, Range(0.2f, 1f)] private float highSpeedSteeringMultiplier = 0.48f;

        [Header("Input")]
        [SerializeField] private bool readLegacyInput = true;

        private Rigidbody body;
        private float throttle;
        private float steering;
        private bool braking;
        private bool handbraking;
        private int motorAxleCount;

        public float SpeedKph => body == null ? 0f : body.velocity.magnitude * 3.6f;
        public float ForwardSpeedKph => body == null ? 0f : Vector3.Dot(body.velocity, transform.forward) * 3.6f;
        public float Throttle => throttle;
        public float Steering => steering;
        public bool IsGrounded { get; private set; }

        private void Awake()
        {
            body = GetComponent<Rigidbody>();
            body.centerOfMass += centerOfMassOffset;
            body.interpolation = RigidbodyInterpolation.Interpolate;
            body.collisionDetectionMode = CollisionDetectionMode.ContinuousDynamic;
            CacheMotorAxles();
        }

        private void OnValidate()
        {
            if (axles == null) axles = new List<VehicleAxle>();
            CacheMotorAxles();
        }

        private void CacheMotorAxles()
        {
            motorAxleCount = 0;
            if (axles == null) return;
            for (int i = 0; i < axles.Count; i++)
                if (axles[i] != null && axles[i].motor) motorAxleCount++;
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
            if (body == null || axles == null || axles.Count == 0) return;
            IsGrounded = false;
            for (int i = 0; i < axles.Count; i++)
            {
                VehicleAxle axle = axles[i];
                if (axle == null) continue;
                IsGrounded |= IsWheelGrounded(axle.leftWheel) || IsWheelGrounded(axle.rightWheel);
            }

            ApplyDownforce();
            ApplyAntiRoll();
            ApplyAxleForces();
        }

        private void ApplyDownforce()
        {
            if (downforce <= 0f) return;
            body.AddForce(-transform.up * downforce * body.velocity.magnitude, ForceMode.Force);
        }

        private void ApplyAxleForces()
        {
            float forwardSpeed = ForwardSpeedKph;
            bool movingForward = forwardSpeed > 2f;
            bool movingBackward = forwardSpeed < -2f;

            // Opposite-direction input first slows the car; it only becomes reverse/forward drive near a stop.
            bool directionChangeBrake = (throttle < -0.05f && movingForward) ||
                                        (throttle > 0.05f && movingBackward);
            float driveInput = directionChangeBrake ? 0f : throttle;
            bool serviceBrake = braking || directionChangeBrake;
            if (!serviceBrake && Mathf.Abs(driveInput) < 0.03f && rollingResistance > 0f)
                body.AddForce(-body.velocity * rollingResistance, ForceMode.Force);

            float speedFactor = Mathf.Clamp01(SpeedKph / maxSpeedKph);
            float torqueFactor = Mathf.Max(0f, torqueBySpeed.Evaluate(speedFactor));
            float reverseScale = driveInput < 0f ? reverseTorqueMultiplier : 1f;
            float totalDriveTorque = peakTorque * driveInput * torqueFactor * reverseScale;
            float totalBrake = serviceBrake ? brakeTorque : 0f;

            float steeringSpeedFactor = Mathf.Lerp(1f, highSpeedSteeringMultiplier,
                Mathf.Clamp01(SpeedKph / steeringFadeSpeedKph));
            float steerAngle = steering * maxSteerAngle * steeringSpeedFactor;
            float speedLimiterBrake = SpeedKph > maxSpeedKph && driveInput * forwardSpeed > 0f
                ? brakeTorque * Mathf.Clamp01((SpeedKph - maxSpeedKph) / 12f)
                : 0f;

            for (int i = 0; i < axles.Count; i++)
            {
                VehicleAxle axle = axles[i];
                if (axle == null) continue;

                float axleTorque = axle.motor && motorAxleCount > 0 ? totalDriveTorque / motorAxleCount : 0f;
                float axleBrake = Mathf.Max(totalBrake, speedLimiterBrake);
                if (axle.handbrake && handbraking)
                    axleBrake = Mathf.Max(axleBrake, handbrakeTorque);

                ApplyWheel(axle.leftWheel, axle.steering ? steerAngle : 0f, axleTorque * 0.5f, axleBrake);
                ApplyWheel(axle.rightWheel, axle.steering ? steerAngle : 0f, axleTorque * 0.5f, axleBrake);
                SyncWheel(axle.leftWheel, axle.leftVisual);
                SyncWheel(axle.rightWheel, axle.rightVisual);
            }
        }

        private static bool IsWheelGrounded(WheelCollider wheel)
        {
            return wheel != null && wheel.GetGroundHit(out _);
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
            if (antiRollForce <= 0f) return;
            for (int i = 0; i < axles.Count; i++)
            {
                VehicleAxle axle = axles[i];
                if (axle == null || axle.leftWheel == null || axle.rightWheel == null) continue;

                float leftTravel = GetSuspensionTravel(axle.leftWheel);
                float rightTravel = GetSuspensionTravel(axle.rightWheel);
                float force = (leftTravel - rightTravel) * antiRollForce;

                if (axle.leftWheel.GetGroundHit(out WheelHit leftHit))
                    body.AddForceAtPosition(axle.leftWheel.transform.up * -force, leftHit.point, ForceMode.Force);
                if (axle.rightWheel.GetGroundHit(out WheelHit rightHit))
                    body.AddForceAtPosition(axle.rightWheel.transform.up * force, rightHit.point, ForceMode.Force);
            }
        }

        private static float GetSuspensionTravel(WheelCollider wheel)
        {
            if (wheel.suspensionDistance <= 0.001f) return 1f;
            return wheel.GetGroundHit(out WheelHit hit)
                ? Mathf.Clamp01((-wheel.transform.InverseTransformPoint(hit.point).y - wheel.radius) / wheel.suspensionDistance)
                : 1f;
        }
    }
}
