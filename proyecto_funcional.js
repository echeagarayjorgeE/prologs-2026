// Materia: Programación Lógica Funcional
// Actividad Práctica: Modelado Funcional de un Agente de IA
// Objetivo: Modelar las acciones y restricciones de un agente de código utilizando
// programación funcional, asegurando la inmutabilidad del sistema.
//
// Ejecutar con: node proyecto_funcional.js
//
// Caso hipotético: Servidor del Tecnológico (universidad)
// El Departamento de Sistemas del Tecnológico usa un agente de IA para dar
// mantenimiento al servidor institucional. El agente debe respetar los permisos
// de cada rol y no poner en riesgo archivos críticos del servidor.
//
//   Agentes (roles)
//   tecnico_mantenimiento   -> Técnico de mantenimiento
//   personal_consulta       -> Personal de consulta
//   administrador_servidor  -> Administrador del servidor
//
//   Recursos (carpeta servidor_tec/)
//   config_servidor.txt              -> Archivo de configuración del servidor
//   datos/base_datos_institucional.db -> Base de datos institucional
//   datos/reporte_mantenimiento.csv  -> Reporte o registro de mantenimiento
//   datos/registro_temporal_servidor.log -> Registro temporal del servidor
//   scripts/script_limpieza.sh       -> Script de limpieza
//   scripts/script_respaldos.sh      -> Script de respaldos


// Definición del Estado Inmutable: Los estudiantes definirán el entorno (archivos,
// niveles de criticidad, respaldos y permisos del agente) como una estructura de
// datos inmutable.

// Congela un objeto y todo lo que tiene dentro (inmutabilidad profunda)
const congelar = (obj) => {
  Object.values(obj).forEach((v) => {
    if (typeof v === "object" && v !== null) congelar(v);
  });
  return Object.freeze(obj);
};

const estadoInicial = congelar({
  archivos: {
    // Archivo de configuración del servidor
    "servidor_tec/config_servidor.txt":          { criticidad: "alta",  contenido: "servidor=tec.edu.mx;puerto=8080" },
    // Reporte o registro de mantenimiento
    "servidor_tec/datos/reporte_mantenimiento.csv":   { criticidad: "media", contenido: "fecha,equipo,estado;2026-11-30,lab_computo_A,ok" },
    // Base de datos institucional (alumnos, docentes y personal)
    "servidor_tec/datos/base_datos_institucional.db":   { criticidad: "media", contenido: "alumnos,docentes,personal" },
    // Registro temporal del servidor
    "servidor_tec/datos/registro_temporal_servidor.log":  { criticidad: "baja",  contenido: "arranque del servidor OK" },
    // Script de limpieza (toca la configuración del servidor)
    "servidor_tec/scripts/script_limpieza.sh": { criticidad: "media", contenido: "rm config", modifica: "servidor_tec/config_servidor.txt" },
    // Script de respaldos (copia el reporte de mantenimiento)
    "servidor_tec/scripts/script_respaldos.sh": { criticidad: "baja",  contenido: "cp reporte", modifica: "servidor_tec/respaldos/reporte_mantenimiento_bak.csv" },
  },
  respaldos: ["servidor_tec/datos/reporte_mantenimiento.csv"],
  permisos: {
    tecnico_mantenimiento: ["leer", "escribir", "ejecutar", "borrar"], // Técnico de mantenimiento
    personal_consulta: ["leer"],                                   // Personal de consulta
    administrador_servidor:  ["leer", "escribir", "ejecutar", "borrar"], // Administrador del servidor
  },
  // El técnico no puede tocar la configuración del servidor; el admin sí tiene
  // permiso, pero aun así recibe una Alerta Crítica por ser un archivo de criticidad alta.
  denegaciones: {
    tecnico_mantenimiento: { "servidor_tec/config_servidor.txt": ["escribir", "borrar"] },
  },
});


// Cambio de Paradigma: El agente no ejecutará instrucciones que alteren las variables
// directamente (cero efectos secundarios). Las acciones del agente (leer, escribir,
// borrar, ejecutar) se modelarán como funciones puras de orden superior.

// Resultados posibles
const EXITO = "Éxito";
const ERROR_PERMISO = "Error de Permiso";
const ALERTA_CRITICA = "Alerta Crítica";

// Reglas puras: solo consultan el estado, nunca lo cambian
const existe = (estado, ruta) => ruta in estado.archivos;

const tienePermiso = (estado, agente, accion, ruta) =>
  (estado.permisos[agente] ?? []).includes(accion) &&
  !((estado.denegaciones[agente] ?? {})[ruta] ?? []).includes(accion);

const esCritico = (estado, ruta) =>
  existe(estado, ruta) && estado.archivos[ruta].criticidad === "alta";

const tieneRespaldo = (estado, ruta) => estado.respaldos.includes(ruta);

const esEjecutable = (estado, ruta) =>
  existe(estado, ruta) && "modifica" in estado.archivos[ruta];

// Función de orden superior: recibe la regla de riesgo y la transformación del estado,
// y devuelve la "acción-función" del agente.
const crearAccion = (nombre, hayRiesgo, transformar) => (estado, tarea) => {
  const { agente, ruta } = tarea;

  if (!existe(estado, ruta) && nombre !== "escribir")
    return { resultado: ERROR_PERMISO, mensaje: `${ruta} no existe`, estado };

  if (!tienePermiso(estado, agente, nombre, ruta))
    return { resultado: ERROR_PERMISO, mensaje: `${agente} no puede ${nombre} ${ruta}`, estado };

  if (nombre === "ejecutar" && !esEjecutable(estado, ruta))
    return { resultado: ERROR_PERMISO, mensaje: `${ruta} no es ejecutable`, estado };

  if (hayRiesgo(estado, tarea))
    return { resultado: ALERTA_CRITICA, mensaje: `${nombre} ${ruta} bloqueado por riesgo`, estado };

  // Se devuelve una estructura NUEVA; la anterior queda intacta
  return {
    resultado: EXITO,
    mensaje: `${agente} pudo ${nombre} ${ruta}`,
    estado: congelar(transformar(estado, tarea)),
  };
};

// Evaluación de Consecuencias: Cada "acción-función" recibirá el estado actual del
// sistema y los parámetros de la tarea. La función evaluará las reglas (ej. si hay
// permisos o riesgos) y devolverá un resultado de resultado el estado de la operación
// (Éxito, Error de Permiso, Alerta Crítica) y una estructura de datos actualizada,
// dejando intacta la estructura de datos anterior.

const leer = crearAccion(
  "leer",
  () => false,
  (estado) => estado
);

const escribir = crearAccion(
  "escribir",
  (estado, { ruta }) => esCritico(estado, ruta),
  (estado, { ruta, contenido }) => ({
    ...estado,
    archivos: {
      ...estado.archivos,
      [ruta]: { ...(estado.archivos[ruta] ?? { criticidad: "baja" }), contenido },
    },
  })
);

const borrar = crearAccion(
  "borrar",
  (estado, { ruta }) =>
    esCritico(estado, ruta) ||
    (estado.archivos[ruta].criticidad !== "baja" && !tieneRespaldo(estado, ruta)),
  (estado, { ruta }) => ({
    ...estado,
    archivos: Object.fromEntries(
      Object.entries(estado.archivos).filter(([nombre]) => nombre !== ruta)
    ),
  })
);

const ejecutar = crearAccion(
  "ejecutar",
  (estado, { ruta }) => esCritico(estado, estado.archivos[ruta].modifica),
  (estado) => estado
);


// Se exportan las funciones para poder probarlas desde pruebas_funcional.js
module.exports = { estadoInicial, leer, escribir, borrar, ejecutar, EXITO, ERROR_PERMISO, ALERTA_CRITICA };


// --- SIMULACIÓN ---
// Solo corre cuando se ejecuta este archivo directamente (node proyecto_funcional.js)
if (require.main === module) {

const tareas = [
  { accion: leer,     agente: "tecnico_mantenimiento", ruta: "servidor_tec/datos/reporte_mantenimiento.csv" },
  { accion: escribir, agente: "tecnico_mantenimiento", ruta: "servidor_tec/config_servidor.txt", contenido: "puerto=9090" },
  { accion: escribir, agente: "tecnico_mantenimiento", ruta: "servidor_tec/datos/reporte_mantenimiento.csv", contenido: "fecha,equipo,estado;2026-12-01,lab_computo_B,ok" },
  { accion: borrar,   agente: "tecnico_mantenimiento", ruta: "servidor_tec/datos/base_datos_institucional.db" },
  { accion: borrar,   agente: "tecnico_mantenimiento", ruta: "servidor_tec/datos/registro_temporal_servidor.log" },
  { accion: ejecutar, agente: "tecnico_mantenimiento", ruta: "servidor_tec/scripts/script_limpieza.sh" },
  { accion: ejecutar, agente: "tecnico_mantenimiento", ruta: "servidor_tec/scripts/script_respaldos.sh" },
  { accion: borrar,   agente: "personal_consulta", ruta: "servidor_tec/datos/reporte_mantenimiento.csv" },
  { accion: leer,     agente: "administrador_servidor",  ruta: "servidor_tec/datos/base_datos_institucional.db" },
  { accion: escribir, agente: "administrador_servidor",  ruta: "servidor_tec/config_servidor.txt", contenido: "servidor=tec.edu.mx;puerto=9090" },
];

// reduce encadena las tareas: cada una recibe el estado que dejó la anterior
const { estado: estadoFinal, bitacora } = tareas.reduce(
  ({ estado, bitacora }, { accion, ...tarea }) => {
    const r = accion(estado, tarea);
    return { estado: r.estado, bitacora: [...bitacora, `[${r.resultado}] ${r.mensaje}`] };
  },
  { estado: estadoInicial, bitacora: [] }
);

console.log("BITÁCORA DEL AGENTE DE IA - SERVIDOR DEL TECNOLÓGICO");
bitacora.forEach((linea, i) => console.log(`${i + 1}. ${linea}`));

console.log("\nINMUTABILIDAD");
console.log("Archivos en el estado inicial:", Object.keys(estadoInicial.archivos).length);
console.log("Archivos en el estado final:  ", Object.keys(estadoFinal.archivos).length);
console.log("Reporte de mantenimiento inicial:", estadoInicial.archivos["servidor_tec/datos/reporte_mantenimiento.csv"].contenido);
console.log("Reporte de mantenimiento final:  ", estadoFinal.archivos["servidor_tec/datos/reporte_mantenimiento.csv"].contenido);
console.log("¿El estado inicial sigue congelado?", Object.isFrozen(estadoInicial.archivos));
}
