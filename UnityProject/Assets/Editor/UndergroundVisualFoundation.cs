using System.IO;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.Rendering.Universal;
using UnityEngine.SceneManagement;

namespace Underground.EditorTools
{
    public static class UndergroundVisualFoundation
    {
        private const string ArtRoot = "Assets/Art";
        private const string MaterialsRoot = "Assets/Materials";
        private const string SettingsRoot = "Assets/Settings";

        [MenuItem("UNDERGROUND/Build Visual Foundation")]
        public static void BuildVisualFoundation()
        {
            EnsureFolder(ArtRoot);
            EnsureFolder(MaterialsRoot);
            EnsureFolder(SettingsRoot);
            CreateMaterials();
            SetupSceneLightingAndPost();
            ConfigureProjectQuality();
            AssetDatabase.SaveAssets();
            AssetDatabase.Refresh();
            Debug.Log("UNDERGROUND visual foundation created: linear color, URP-ready camera, global grading volume and automotive material presets. Final art assets are still required.");
        }

        [MenuItem("UNDERGROUND/Import Repository Starter Models")]
        public static void ImportRepositoryStarterModels()
        {
            string projectRoot = Directory.GetParent(Application.dataPath).FullName;
            string repositoryRoot = Directory.GetParent(projectRoot).FullName;
            CopyGlbDirectory(Path.Combine(repositoryRoot, "assets", "cars"), Path.Combine(ArtRoot, "Cars"));
            CopyGlbDirectory(Path.Combine(repositoryRoot, "assets", "town"), Path.Combine(ArtRoot, "Town"));
            AssetDatabase.Refresh();
            Debug.Log("Copied available repository GLB starter models into Assets/Art. Use glTFast's importer to create Unity assets/prefabs; these are stylized placeholders, not final photorealistic art.");
        }

        private static void CreateMaterials()
        {
            Shader lit = Shader.Find("Universal Render Pipeline/Lit");
            if (lit == null) lit = Shader.Find("Standard");
            if (lit == null)
            {
                Debug.LogError("No supported Lit shader found. Assign the URP pipeline before building materials.");
                return;
            }

            CreateMaterial("VehiclePaint_DeepMetallic", lit, new Color(0.025f, 0.12f, 0.32f), 0.82f, 0.78f);
            CreateMaterial("VehiclePaint_RacingRed", lit, new Color(0.62f, 0.018f, 0.012f), 0.76f, 0.82f);
            CreateMaterial("VehiclePaint_PearlWhite", lit, new Color(0.82f, 0.85f, 0.88f), 0.58f, 0.9f);
            CreateMaterial("VehicleTrim_Rubber", lit, new Color(0.018f, 0.02f, 0.023f), 0.02f, 0.32f);
            CreateMaterial("VehicleGlass_Tinted", lit, new Color(0.035f, 0.075f, 0.095f), 0.55f, 0.92f);
            CreateMaterial("Road_Asphalt", lit, new Color(0.075f, 0.082f, 0.09f), 0.0f, 0.94f);
            CreateMaterial("Road_Concrete", lit, new Color(0.36f, 0.37f, 0.35f), 0.0f, 0.88f);
        }

        private static void CreateMaterial(string name, Shader shader, Color color, float metallic, float smoothness)
        {
            string path = MaterialsRoot + "/" + name + ".mat";
            Material material = AssetDatabase.LoadAssetAtPath<Material>(path);
            if (material == null)
            {
                material = new Material(shader);
                AssetDatabase.CreateAsset(material, path);
            }
            material.shader = shader;
            if (material.HasProperty("_BaseColor")) material.SetColor("_BaseColor", color);
            else material.color = color;
            if (material.HasProperty("_Metallic")) material.SetFloat("_Metallic", metallic);
            if (material.HasProperty("_Smoothness")) material.SetFloat("_Smoothness", smoothness);
            EditorUtility.SetDirty(material);
        }

        private static void SetupSceneLightingAndPost()
        {
            var camera = Camera.main;
            if (camera != null)
            {
                camera.allowHDR = true;
                camera.farClipPlane = 1200f;
                var additional = camera.GetComponent<UniversalAdditionalCameraData>();
                if (additional == null) additional = camera.gameObject.AddComponent<UniversalAdditionalCameraData>();
                additional.renderPostProcessing = true;
                additional.antialiasing = AntialiasingMode.FastApproximateAntialiasing;
                additional.renderShadows = true;
            }

            RenderSettings.ambientMode = AmbientMode.Trilight;
            RenderSettings.ambientSkyColor = new Color(0.42f, 0.53f, 0.68f);
            RenderSettings.ambientEquatorColor = new Color(0.30f, 0.31f, 0.30f);
            RenderSettings.ambientGroundColor = new Color(0.12f, 0.13f, 0.11f);
            RenderSettings.fog = true;
            RenderSettings.fogMode = FogMode.Linear;
            RenderSettings.fogColor = new Color(0.57f, 0.64f, 0.69f);
            RenderSettings.fogStartDistance = 260f;
            RenderSettings.fogEndDistance = 1150f;

            var sunObject = GameObject.Find("Sun - Day Night Cycle") ?? GameObject.Find("Directional Light");
            if (sunObject != null)
            {
                var sun = sunObject.GetComponent<Light>();
                if (sun != null)
                {
                    sun.color = new Color(1f, 0.91f, 0.78f);
                    sun.intensity = 1.25f;
                    sun.shadows = LightShadows.Soft;
                    sun.shadowStrength = 0.82f;
                    sun.shadowResolution = LightShadowResolution.High;
                }
            }

            string profilePath = SettingsRoot + "/UNDERGROUND_GlobalVolume.asset";
            var profile = AssetDatabase.LoadAssetAtPath<VolumeProfile>(profilePath);
            if (profile == null)
            {
                profile = ScriptableObject.CreateInstance<VolumeProfile>();
                AssetDatabase.CreateAsset(profile, profilePath);
            }
            ConfigureOverride(profile, profile.TryGet(out Bloom bloom) ? bloom : profile.Add<Bloom>(true), b =>
            {
                b.intensity.value = 0.18f;
                b.threshold.value = 1.15f;
                b.scatter.value = 0.62f;
            });
            ConfigureOverride(profile, profile.TryGet(out ColorAdjustments color) ? color : profile.Add<ColorAdjustments>(true), c =>
            {
                c.postExposure.value = 0.05f;
                c.contrast.value = 12f;
                c.saturation.value = 7f;
                c.colorFilter.value = new Color(1f, 0.985f, 0.96f);
            });
            ConfigureOverride(profile, profile.TryGet(out Vignette vignette) ? vignette : profile.Add<Vignette>(true), v =>
            {
                v.intensity.value = 0.16f;
                v.smoothness.value = 0.72f;
            });
            ConfigureOverride(profile, profile.TryGet(out Tonemapping tone) ? tone : profile.Add<Tonemapping>(true), t =>
            {
                t.mode.value = TonemappingMode.ACES;
            });

            var volumeObject = GameObject.Find("UNDERGROUND Global Volume");
            if (volumeObject == null) volumeObject = new GameObject("UNDERGROUND Global Volume");
            var volume = volumeObject.GetComponent<Volume>();
            if (volume == null) volume = volumeObject.AddComponent<Volume>();
            volume.isGlobal = true;
            volume.priority = 10f;
            volume.sharedProfile = profile;
            EditorUtility.SetDirty(volumeObject);
            EditorUtility.SetDirty(profile);
            if (SceneManager.GetActiveScene().IsValid())
                EditorSceneManager.MarkSceneDirty(SceneManager.GetActiveScene());
        }

        private static void ConfigureOverride<T>(VolumeProfile profile, T component, System.Action<T> configure) where T : VolumeComponent
        {
            component.active = true;
            configure(component);
            EditorUtility.SetDirty(profile);
        }

        private static void ConfigureProjectQuality()
        {
            PlayerSettings.colorSpace = ColorSpace.Linear;
            QualitySettings.vSyncCount = 1;
            QualitySettings.antiAliasing = 2;
            QualitySettings.shadowDistance = 180f;
            QualitySettings.shadowResolution = ShadowResolution.High;
            QualitySettings.shadowCascades = 2;
        }

        private static void CopyGlbDirectory(string source, string destination)
        {
            if (!Directory.Exists(source))
            {
                Debug.LogWarning("Starter model folder not found: " + source);
                return;
            }
            Directory.CreateDirectory(destination);
            foreach (string file in Directory.GetFiles(source, "*.glb", SearchOption.AllDirectories))
            {
                string target = Path.Combine(destination, Path.GetFileName(file));
                if (!File.Exists(target) || new FileInfo(target).Length != new FileInfo(file).Length)
                    File.Copy(file, target, true);
            }
        }

        private static void EnsureFolder(string path)
        {
            if (AssetDatabase.IsValidFolder(path)) return;
            string parent = Path.GetDirectoryName(path).Replace("\\", "/");
            string folder = Path.GetFileName(path);
            if (!AssetDatabase.IsValidFolder(parent)) EnsureFolder(parent);
            AssetDatabase.CreateFolder(parent, folder);
        }
    }
}
