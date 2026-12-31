import { mkdir, writeFile } from "node:fs/promises";
import { fileURLToPath } from "node:url";
import path from "node:path";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const packs = [
  {
    repository: "kayquer/kit-cidade-lowpoly",
    destination: "city-kit",
    maxBytes: 150 * 1024,
    files: [
      "models/mobiliario/semaforo.glb",
      "models/mobiliario/ponto_onibus.glb",
      "models/mobiliario/banco_praca.glb",
      "models/mobiliario/lixeira.glb",
      "models/vegetacao/ipe_amarelo.glb",
      "models/vegetacao/buriti.glb",
      "models/vegetacao/araucaria.glb",
      "models/vegetacao/arbustos.glb",
      "models/vegetacao/pedras.glb",
      "models/vegetacao/horta.glb",
      "models/comercial/feira_livre.glb",
      "models/comercial/mercado.glb",
      "models/industrial/oficina.glb",
      "models/lazer/clube.glb",
      "models/parques/parque.glb",
      "models/publicos/escola.glb",
      "models/publicos/hospital.glb",
      "models/residencial/casa_media.glb",
      "models/transporte/rodoviaria.glb",
      "models/comercial/loja_esquina.glb",
      "models/comercial/restaurante.glb",
      "models/comercial/hotel.glb",
      "models/comercial/predio_misto.glb",
      "models/comercial/posto_recarga.glb",
      "models/comercial/escritorio.glb",
      "models/comercial/galeria_salas.glb",
      "models/comercial/shopping.glb",
      "models/residencial/casa_alto_padrao.glb",
      "models/residencial/casa_economica.glb",
      "models/residencial/casa_sobrado.glb",
      "models/residencial/predio_apartamentos.glb",
      "models/residencial/conjunto_habitacional.glb",
      "models/industrial/fabrica.glb",
      "models/industrial/galpao.glb",
      "models/industrial/torrefacao_cafe.glb",
      "models/industrial/olaria.glb",
      "models/publicos/posto_saude.glb",
      "models/lazer/estadio.glb",
      "models/lazer/campo_varzea.glb"
    ]
  },
  {
    repository: "kayquer/low-poly-characters-rigged-animated",
    destination: "pedestrians",
    maxBytes: 500 * 1024,
    files: [
      "models/crowd_spectator_man_blue_tshirt.glb",
      "models/crowd_spectator_woman_pink_tshirt.glb",
      "models/crowd_spectator_old_man_straw_hat.glb",
      "models/crowd_spectator_woman_green_polo.glb",
      "models/crowd_mechanic_man_navy_overalls.glb",
      "models/crowd_marshal_man_orange_vest.glb"
    ]
  },
  {
    repository: "kayquer/low-poly-characters-rigged-animated",
    destination: "npcs",
    maxBytes: 450 * 1024,
    files: [
      "models/mentor_zelia.glb",
      "models/rival_driver_breno.glb",
      "models/head_mechanic_dito.glb",
      "models/radio_host_lu.glb",
      "models/driver_academy_head_rafa.glb"
    ]
  },
  {
    repository: "kayquer/rally-cars-low-poly-3d-models",
    destination: "cars",
    maxBytes: 300 * 1024,
    files: [
      "models/rally_convertible_alecrim.glb",
      "models/rally_convertible_pipa.glb",
      "models/rally_minivan_aguaceiro.glb",
      "models/rally_van_correio.glb",
      "models/rally_truck_brutamontes.glb",
      "models/rally_wagon_bonanca.glb",
      "models/rally_hatchback_pitanga.glb",
      "models/rally_sedan_trovador.glb",
      "models/rally_suv_sertao.glb",
      "models/rally_coupe_sideral.glb"
    ]
  }
];

// Premium CC0 vehicles: replace three low-poly placeholders with detailed,
 // independently licensed glTF models (30k+ triangles, PBR materials).
const premiumVehicles = [
  { file: "street_coupe_dengo.glb", url: "https://cdn.3dassets.dev/assets/32488/v1/model.glb" },
  { file: "street_hatchback_bombom.glb", url: "https://cdn.3dassets.dev/assets/32494/v1/model.glb" },
  { file: "rally_suv_itatiaia.glb", url: "https://cdn.3dassets.dev/assets/32502/v1/model.glb" }
];
const premiumDir = path.join(root, "assets", "cars");
await mkdir(premiumDir, { recursive: true });
for (const vehicle of premiumVehicles) {
  const response = await fetch(vehicle.url);
  if (!response.ok) throw new Error(`Could not download premium vehicle ${vehicle.file}: HTTP ${response.status}`);
  const data = Buffer.from(await response.arrayBuffer());
  if (data.subarray(0, 4).toString("ascii") !== "glTF") throw new Error(`Invalid premium GLB: ${vehicle.file}`);
  if (data.length > 5 * 1024 * 1024) throw new Error(`Premium vehicle unexpectedly large: ${vehicle.file} (${data.length} bytes)`);
  await writeFile(path.join(premiumDir, vehicle.file), data);
  console.log(`Downloaded premium CC0 vehicle: ${vehicle.file} (${data.length} bytes)`);
}

for (const pack of packs) {
  const destination = path.join(root, "assets", pack.destination);
  await mkdir(destination, { recursive: true });
  for (const relative of pack.files) {
    const url = `https://raw.githubusercontent.com/${pack.repository}/main/${relative}`;
    const response = await fetch(url);
    if (!response.ok) throw new Error(`Could not download ${relative}: HTTP ${response.status}`);
    const data = Buffer.from(await response.arrayBuffer());
    if (data.subarray(0, 4).toString("ascii") !== "glTF") throw new Error(`Invalid GLB: ${relative}`);
    if (data.length > pack.maxBytes) throw new Error(`Unexpectedly large asset: ${relative} (${data.length} bytes)`);
    const filename = path.basename(relative);
    await writeFile(path.join(destination, filename), data);
    console.log(`Downloaded CC0 ${pack.destination} asset: ${filename} (${data.length} bytes)`);
  }
}
