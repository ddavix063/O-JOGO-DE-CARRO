using UnityEngine;
using UnityEngine.EventSystems;

namespace Underground.Vehicle
{
    public sealed class VehicleTouchButton : MonoBehaviour, IPointerDownHandler, IPointerUpHandler, IPointerExitHandler
    {
        public enum Control { SteerLeft, SteerRight, Accelerate, Reverse, Brake, Handbrake }

        [SerializeField] private VehicleInputRouter input;
        [SerializeField] private Control control;

        public void Configure(VehicleInputRouter router, Control assignedControl)
        {
            input = router;
            control = assignedControl;
        }

        public void OnPointerDown(PointerEventData eventData) => Apply(true);
        public void OnPointerUp(PointerEventData eventData) => Apply(false);
        public void OnPointerExit(PointerEventData eventData) => Apply(false);

        private void Apply(bool pressed)
        {
            if (input == null) return;
            switch (control)
            {
                case Control.SteerLeft:
                    input.SetTouchSteering(pressed ? -1f : 0f);
                    if (!pressed) input.ReleaseTouchSteering();
                    break;
                case Control.SteerRight:
                    input.SetTouchSteering(pressed ? 1f : 0f);
                    if (!pressed) input.ReleaseTouchSteering();
                    break;
                case Control.Accelerate:
                    input.SetTouchThrottle(pressed ? 1f : 0f);
                    if (!pressed) input.ReleaseTouchThrottle();
                    break;
                case Control.Reverse:
                    input.SetTouchThrottle(pressed ? -1f : 0f);
                    if (!pressed) input.ReleaseTouchThrottle();
                    break;
                case Control.Brake: input.SetTouchBrake(pressed); break;
                case Control.Handbrake: input.SetTouchHandbrake(pressed); break;
            }
        }
    }
}