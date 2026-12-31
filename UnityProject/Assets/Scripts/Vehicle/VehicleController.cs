using System;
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

        [Header("Engine baseline")]
        [SerializeField, Min(0f)] private float peakTorque = 520f;
        [SerializeField, Min(1f)] private float maxSpeedKph = 220f;
        [SerializeField] private AnimationCurve torqueBySpeed = AnimationCurve.EaseInOut(0f, 1f, 1f, 0.25f);
        [SerializeField, Range(0.05f, 1f)] private float reverseTorqueMultiplier = 0.58f;
        [SerializeField, Min(0f)] private float rollingResistance = 18f;

        [Header("Steering and brakes")]
        [SerializeField, Min(0f)] private float maxSteerAngle = 31f;
        [SerializeField, Min(0f)] private float brakeTorque = 3200f;
        [SerializeField, Min(0f)] private float handbrakeTorque = 5200f;
        [SerializeField, Min(0.1f)] private float steeringFadeSpeedKph = 150f;
        [SerializeField, Range(0.2f, 1f)] private float highSpeedSteeringMultiplier = 0.48f;

        [Header("Tire model - WheelCollider friction")]
        [SerializeField, Min(0.1f)] private float forwardGrip = 1.35f;
        [SerializeField, Min(0.1f)] private float lateralGrip = 1.55f;
        [SerializeField, Min(0.01f)] private float forwardExtremumSlip = 0.4f;
        [SerializeField, Min(0.01f)] private float lateralExtremumSlip = 0.22f;
        [SerializeField, Min(0f)] private float forwardAsymptoteSlip = 0.8f;
        [SerializeField, Min(0f)] private float lateralAsymptoteSlip = 0.5f;
        [SerializeField, Range(0.05f, 1f)] private float driftGripMultiplier = 0.62f;
        [SerializeField, Min(0f)] private float handbrakeRearGripMultiplier = 0.48f;

        [Header("Suspension and chassis")]
        [SerializeField] private Vector3 centerOfMassOffset = new Vector3(0f, -0.42f, 0.05f);
        [SerializeField, Min(0f)] private float antiRollForce = 6500f;
        [SerializeField, Min(0f)] private float downforce = 65f;
        [SerializeField, Min(0f)] private float aerodynamicDrag = 0.38f;
        [SerializeField, Min(0f)] private float rollingResistanceAtSpeed = 0.018f;

        [Header("Driver aids")]
        [SerializeField] private bool tractionControl = true;
        [SerializeField, Range(0f, 1f)] private float tractionSlipLimit = 0.38f;
        [SerializeField, Range(0f, 1f)] private float tractionCutStrength = 0.7f;
        [SerializeField] private bool abs = true;
        [SerializeField, Range(0f, 1f)] private float absSlipLimit = 0.42f;
        [SerializeField, Range(0f, 1f)] private float absReleaseStrength = 0.65f;

        [Header("Input")]
        [SerializeField] private bool readLegacyInput = true;

        private Rigidbody body;
        private float throttle;
        private float steering;
        private bool braking;
        private bool handbraking;
        private int motorAxleCount;
        private float appliedEngineTorque;

        public float SpeedKph => body == null ? 0f : body.velocity.magnitude * 3.6f;
        public float ForwardSpeedKph => body == null ? 0f : Vector3.Dot(body.velocity, transform.forward) * 3.6f;
        public float LateralSpeedKph => body == null ? 0f : Vector3.Dot(body.velocity, transform.right) * 3.6f;
        public float Throttle => throttle;
        public float Steering => steering;
        public float EngineTorqueNm => appliedEngineTorque;
        public float NormalizedSpeed => maxSpeedKph <= 0f ? 0f : Mathf.Clamp01(SpeedKph / maxSpeedKph);
        public bool IsGrounded { get; private set; }
        public int GroundedWheelCount { get; private set; }
        public float AverageWheelSlip { get; private set; }

        private void Awake()
        {
            body = GetComponent<Rigidbody>();
            body.centerOfMass += centerOfMassOffset;
            body.interpolation = RigidbodyInterpolation.Interpolate;
            body.collisionDetectionMode = CollisionDetectionMode.ContinuousDynamic;
            CacheMotorAxles();
            ConfigureAllTires();
        }

        private void OnValidate()
        {
            if (axles == null) axles = new List<VehicleAxle>();
            CacheMotorAxles();
            if (Application.isPlaying) ConfigureAllTires();
        }

        private void CacheMotorAxles()
        {
            motorAxleCount = 0;
            if (axles == null) return;
            for (int i = 0; i < axles.Count; i++)
                if (axles[i] != null && axles[i].motor) motorAxleCount++;
        }

        private void ConfigureAllTires()
        {
            if (axles == null) return;
            for (int i = 0; i < axles.Count; i++)
            {
                VehicleAxle axle = axles[i];
                if (axle == null) continue;
                ConfigureTire(axle.leftWheel);
                ConfigureTire(axle.rightWheel);
            }
        }

        private void ConfigureTire(WheelCollider wheel)
        {
            if (wheel == null) return;
            WheelFrictionCurve forward = wheel.forwardFriction;
            forward.extremumSlip = forwardExtremumSlip;
            forward.extremumValue = forwardGrip;
            forward.asymptoteSlip = Mathf.Max(forwardExtremumSlip, forwardAsymptoteSlip);
            forward.asymptoteValue = forwardGrip * 0.72f;
            forward.stiffness = 1f;
            wheel.forwardFriction = forward;

            WheelFrictionCurve sideways = wheel.sidewaysFriction;
            sideways.extremumSlip = lateralExtremumSlip;
            sideways.extremumValue = lateralGrip;
            sideways.asymptoteSlip = Mathf.Max(lateralExtremumSlip, lateralAsymptoteSlip);
            sideways.asymptoteValue = lateralGrip * 0.7f;
            sideways.stiffness = 1f;
            wheel.sidewaysFriction = sideways;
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

            GroundedWheelCount = 0;
            float totalSlip = 0f;
            int measuredWheels = 0;
            for (int i = 0; i < axles.Count; i++)
            {
                VehicleAxle axle = axles[i];
                if (axle == null) continue;
                MeasureWheel(axle.leftWheel, ref totalSlip, ref measuredWheels);
                MeasureWheel(axle.rightWheel, ref totalSlip, ref measuredWheels);
            }
            IsGrounded = GroundedWheelCount > 0;
            AverageWheelSlip = measuredWheels > 0 ? totalSlip / measuredWheels : 0f;

            ApplyAerodynamics();
            ApplyAntiRoll();
            ApplyAxleForces();
        }

        private void MeasureWheel(WheelCollider wheel, ref float totalSlip, ref int measuredWheels)
        {
            if (wheel == null || !wheel.GetGroundHit(out WheelHit hit)) return;
            GroundedWheelCount++;
            totalSlip += Mathf.Abs(hit.forwardSlip) + Mathf.Abs(hit.sidewaysSlip);
            measuredWheels++;
        }

        private void ApplyAerodynamics()
        {
            float speed = body.velocity.magnitude;
            if (speed < 0.1f) return;
            if (downforce > 0f)
                body.AddForce(-transform.up * downforce * speed, ForceMode.Force);
            if (aerodynamicDrag > 0f)
                body.AddForce(-body.velocity * speed * aerodynamicDrag, ForceMode.Force);
            if (rollingResistanceAtSpeed > 0f)
                body.AddForce(-body.velocity * rollingResistanceAtSpeed, ForceMode.Force);
        }

        private void ApplyAxleForces()
        {
            float forwardSpeed = ForwardSpeedKph;
            bool movingForward = forwardSpeed > 2f;
            bool movingBackward = forwardSpeed < -2f;
            bool directionChangeBrake = (throttle < -0.05f && movingForward) ||
                                        (throttle > 0.05f && movingBackward);
            float driveInput = directionChangeBrake ? 0f : throttle;
            bool serviceBrake = braking || directionChangeBrake;

            if (!serviceBrake && Mathf.Abs(driveInput) < 0.03f && rollingResistance > 0f)
                body.AddForce(-body.velocity * rollingResistance, ForceMode.Force);

            float speedFactor = Mathf.Clamp01(SpeedKph / maxSpeedKph);
            float torqueFactor = Mathf.Max(0f, torqueBySpeed.Evaluate(speedFactor));
            float reverseScale = driveInput < 0f ? reverseTorqueMultiplier : 1f;
            float tractionScale = tractionControl && AverageWheelSlip > tractionSlipLimit
                ? Mathf.Lerp(1f, 1f - tractionCutStrength,
                    Mathf.InverseLerp(tractionSlipLimit, tractionSlipLimit + 0.8f, AverageWheelSlip))
                : 1f;
            appliedEngineTorque = peakTorque * driveInput * torqueFactor * reverseScale * tractionScale;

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
                float axleTorque = axle.motor && motorAxleCount > 0
                    ? appliedEngineTorque / motorAxleCount
                    : 0f;
                float axleBrake = serviceBrake ? brakeTorque : 0f;
                axleBrake = Mathf.Max(axleBrake, speedLimiterBrake);
                if (axle.handbrake && handbraking)
                    axleBrake = Mathf.Max(axleBrake, handbrakeTorque);

                ApplyWheel(axle.leftWheel, axle.steering ? steerAngle : 0f,
                    axleTorque * 0.5f, axleBrake, axle.handbrake && handbraking);
                ApplyWheel(axle.rightWheel, axle.steering ? steerAngle : 0f,
                    axleTorque * 0.5f, axleBrake, axle.handbrake && handbraking);
                SyncWheel(axle.leftWheel, axle.leftVisual);
                SyncWheel(axle.rightWheel, axle.rightVisual);
            }
        }

        private void ApplyWheel(WheelCollider wheel, float steerAngle, float motorTorque,
            float requestedBrake, bool rearHandbrake)
        {
            if (wheel == null) return;
            wheel.steerAngle = steerAngle;
            wheel.motorTorque = motorTorque;

            float brake = requestedBrake;
            if (abs && brake > 0f && wheel.GetGroundHit(out WheelHit hit) &&
                Mathf.Abs(hit.forwardSlip) > absSlipLimit)
            {
                float release = Mathf.InverseLerp(absSlipLimit, absSlipLimit + 0.8f,
                    Mathf.Abs(hit.forwardSlip));
                brake *= 1f - absReleaseStrength * release;
            }
            wheel.brakeTorque = brake;
            ApplyDynamicGrip(wheel, rearHandbrake);
        }

        private void ApplyDynamicGrip(WheelCollider wheel, bool rearHandbrake)
        {
            WheelFrictionCurve forward = wheel.forwardFriction;
            WheelFrictionCurve sideways = wheel.sidewaysFriction;
            float grip = rearHandbrake ? handbrakeRearGripMultiplier : 1f;
            if (rearHandbrake) grip *= driftGripMultiplier;
            forward.stiffness = grip;
            sideways.stiffness = grip;
            wheel.forwardFriction = forward;
            wheel.sidewaysFriction = sideways;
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
                    body.AddForceAtPosition(axle.leftWheel.transform.up * -force,
                        leftHit.point, ForceMode.Force);
                if (axle.rightWheel.GetGroundHit(out WheelHit rightHit))
                    body.AddForceAtPosition(axle.rightWheel.transform.up * force,
                        rightHit.point, ForceMode.Force);
            }
        }

        private static float GetSuspensionTravel(WheelCollider wheel)
        {
            if (wheel.suspensionDistance <= 0.001f) return 1f;
            return wheel.GetGroundHit(out WheelHit hit)
                ? Mathf.Clamp01((-wheel.transform.InverseTransformPoint(hit.point).y - wheel.radius) /
                    wheel.suspensionDistance)
                : 1f;
        }
    }
}
