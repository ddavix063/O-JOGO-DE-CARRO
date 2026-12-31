using UnityEngine;
using UnityEngine.UI;

namespace Underground.Racing
{
    [DisallowMultipleComponent]
    public sealed class RaceProgression : MonoBehaviour
    {
        [SerializeField, Min(1)] private int totalLaps = 3;
        [SerializeField] private Text hudText;
        [SerializeField] private Underground.Vehicle.VehicleController player;
        [SerializeField] private float currentLapSeconds;
        [SerializeField] private float bestLapSeconds;
        [SerializeField] private int completedLaps;
        [SerializeField] private int expectedCheckpoint = 0;
        [SerializeField] private bool raceStarted;
        [SerializeField] private bool raceFinished;

        public int CompletedLaps => completedLaps;
        public bool RaceFinished => raceFinished;

        private void Update()
        {
            if (raceStarted && !raceFinished) currentLapSeconds += Time.deltaTime;
            UpdateHud();
        }

        public void PassGate(int gateIndex, Underground.Vehicle.VehicleController vehicle)
        {
            if (raceFinished || vehicle == null || (player != null && vehicle != player)) return;

            if (gateIndex == 0)
            {
                if (!raceStarted)
                {
                    raceStarted = true;
                    currentLapSeconds = 0f;
                    expectedCheckpoint = 1;
                    return;
                }

                if (expectedCheckpoint != 4) return;

                float completedTime = currentLapSeconds;
                if (bestLapSeconds <= 0f || completedTime < bestLapSeconds)
                    bestLapSeconds = completedTime;
                completedLaps++;
                currentLapSeconds = 0f;
                expectedCheckpoint = 1;
                if (completedLaps >= totalLaps) raceFinished = true;
                return;
            }

            if (raceStarted && gateIndex == expectedCheckpoint)
                expectedCheckpoint++;
        }

        private void UpdateHud()
        {
            if (hudText == null) return;
            float speed = player != null ? player.GetComponent<Rigidbody>().velocity.magnitude * 3.6f : 0f;
            string status = raceFinished ? "FINISH" : raceStarted ? "RACE" : "READY";
            string best = bestLapSeconds > 0f ? FormatTime(bestLapSeconds) : "--:--.---";
            hudText.text = "UNDERGROUND  /  " + status +
                "\nLAP  " + Mathf.Min(completedLaps + 1, totalLaps) + " / " + totalLaps +
                "\nTIME  " + FormatTime(currentLapSeconds) +
                "\nBEST  " + best +
                "\n" + Mathf.RoundToInt(speed) + " KM/H";
        }

        private static string FormatTime(float seconds)
        {
            int minutes = Mathf.FloorToInt(seconds / 60f);
            float remainder = seconds - minutes * 60f;
            return minutes.ToString("00") + ":" + remainder.ToString("00.000");
        }
    }

    [DisallowMultipleComponent]
    [RequireComponent(typeof(BoxCollider))]
    public sealed class RaceCheckpointGate : MonoBehaviour
    {
        [SerializeField] private RaceProgression race;
        [SerializeField, Range(0, 3)] private int gateIndex;

        public void Configure(RaceProgression progression, int index)
        {
            race = progression;
            gateIndex = index;
            BoxCollider trigger = GetComponent<BoxCollider>();
            trigger.isTrigger = true;
        }

        private void OnTriggerEnter(Collider other)
        {
            var vehicle = other.GetComponentInParent<Underground.Vehicle.VehicleController>();
            if (vehicle != null && race != null) race.PassGate(gateIndex, vehicle);
        }
    }
}