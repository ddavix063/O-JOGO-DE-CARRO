using UnityEngine;

namespace Underground.Vehicle
{
    [DisallowMultipleComponent]
    [RequireComponent(typeof(VehicleController))]
    public sealed class VehicleInputRouter : MonoBehaviour
    {
        [Header("Input")]
        [SerializeField] private bool enableKeyboard = true;
        [SerializeField, Range(0.01f, 1f)] private float steeringResponse = 8f;
        [SerializeField, Range(0.01f, 1f)] private float throttleResponse = 10f;

        private VehicleController vehicle;
        private float touchSteering;
        private float touchThrottle;
        private bool touchBrake;
        private bool touchHandbrake;
        private bool touchSteeringActive;
        private bool touchThrottleActive;
        private float currentSteering;
        private float currentThrottle;

        public float SteeringInput => currentSteering;
        public float ThrottleInput => currentThrottle;

        private void Awake()
        {
            vehicle = GetComponent<VehicleController>();
            if (vehicle != null) vehicle.enabled = true;
        }

        private void Update()
        {
            float keyboardSteer = enableKeyboard ? Input.GetAxisRaw("Horizontal") : 0f;
            float keyboardThrottle = enableKeyboard ? Input.GetAxisRaw("Vertical") : 0f;
            float targetSteer = touchSteeringActive ? touchSteering : keyboardSteer;
            float targetThrottle = touchThrottleActive ? touchThrottle : keyboardThrottle;

            currentSteering = Mathf.MoveTowards(currentSteering, targetSteer,
                steeringResponse * Time.deltaTime);
            currentThrottle = Mathf.MoveTowards(currentThrottle, targetThrottle,
                throttleResponse * Time.deltaTime);

            bool brake = touchBrake || (enableKeyboard && Input.GetKey(KeyCode.Space));
            bool handbrake = touchHandbrake ||
                (enableKeyboard && (Input.GetKey(KeyCode.LeftShift) || Input.GetKey(KeyCode.RightShift)));

            if (vehicle != null)
                vehicle.SetDriverInput(currentThrottle, currentSteering, brake, handbrake);
        }

        // Positive steering is RIGHT; negative steering is LEFT.
        public void SetTouchSteering(float value)
        {
            touchSteering = Mathf.Clamp(value, -1f, 1f);
            touchSteeringActive = true;
        }

        public void ReleaseTouchSteering()
        {
            touchSteering = 0f;
            touchSteeringActive = false;
        }

        // Positive throttle accelerates forward; negative throttle selects reverse.
        public void SetTouchThrottle(float value)
        {
            touchThrottle = Mathf.Clamp(value, -1f, 1f);
            touchThrottleActive = true;
        }

        public void ReleaseTouchThrottle()
        {
            touchThrottle = 0f;
            touchThrottleActive = false;
        }

        public void SetTouchBrake(bool pressed) => touchBrake = pressed;
        public void SetTouchHandbrake(bool pressed) => touchHandbrake = pressed;
    }
}