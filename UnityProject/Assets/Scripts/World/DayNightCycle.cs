using UnityEngine;

namespace Underground.World
{
    public sealed class DayNightCycle : MonoBehaviour
    {
        [SerializeField] private Light sun;
        [SerializeField, Range(0f, 24f)] private float timeOfDay = 16f;
        [SerializeField, Min(0.1f)] private float fullDayLengthMinutes = 18f;
        [SerializeField] private Gradient ambientColor;
        [SerializeField] private AnimationCurve sunIntensity = AnimationCurve.EaseInOut(0f, 0f, 1f, 1f);

        public float TimeOfDay => timeOfDay;

        private void Reset()
        {
            ambientColor = new Gradient();
            ambientColor.SetKeys(
                new[] {
                    new GradientColorKey(new Color(0.025f, 0.035f, 0.09f), 0f),
                    new GradientColorKey(new Color(1f, 0.48f, 0.25f), 0.22f),
                    new GradientColorKey(new Color(0.55f, 0.72f, 0.95f), 0.5f),
                    new GradientColorKey(new Color(1f, 0.42f, 0.2f), 0.78f),
                    new GradientColorKey(new Color(0.025f, 0.035f, 0.09f), 1f)
                },
                new[] {
                    new GradientAlphaKey(1f, 0f),
                    new GradientAlphaKey(1f, 1f)
                });
        }

        private void Update()
        {
            timeOfDay = (timeOfDay + 24f * Time.deltaTime / (fullDayLengthMinutes * 60f)) % 24f;
            float normalizedTime = timeOfDay / 24f;

            if (sun != null)
            {
                sun.transform.rotation = Quaternion.Euler((normalizedTime * 360f) - 90f, 170f, 0f);
                sun.intensity = sunIntensity.Evaluate(Mathf.Clamp01(Mathf.Sin(normalizedTime * Mathf.PI)));
            }

            if (ambientColor != null)
                RenderSettings.ambientLight = ambientColor.Evaluate(normalizedTime);
        }
    }
}
