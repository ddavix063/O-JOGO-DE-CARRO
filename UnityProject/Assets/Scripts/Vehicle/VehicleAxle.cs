using System;
using UnityEngine;

namespace Underground.Vehicle
{
    [Serializable]
    public sealed class VehicleAxle
    {
        public WheelCollider leftWheel;
        public WheelCollider rightWheel;
        public Transform leftVisual;
        public Transform rightVisual;
        public bool motor;
        public bool steering;
        public bool handbrake;
    }
}
