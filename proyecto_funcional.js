// Materia: Programación Lógica Funcional
// Actividad Práctica: Modelado Funcional de un Agente de IA
// Objetivo: Modelar las acciones y restricciones de un agente de código utilizando
// programación funcional, asegurando la inmutabilidad del sistema.
//
// Ejecutar con: node proyecto_funcional.js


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
    "ruta/config.txt":          { criticidad: "alta",  contenido: "puerto=8080" },
    "ruta/datos/reporte.csv":   { criticidad: "media", contenido: "ventas,100" },
    "ruta/datos/clientes.db":   { criticidad: "media", contenido: "clientes" },
    "ruta/datos/temporal.log":  { criticidad: "baja",  contenido: "log" },
    "ruta/scripts/limpieza.sh": { criticidad: "media", contenido: "rm config", modifica: "ruta/config.txt" },
    "ruta/scripts/respaldo.sh": { criticidad: "baja",  contenido: "cp reporte", modifica: "ruta/backup/reporte_bak.csv" },
  },
  respaldos: ["ruta/datos/reporte.csv"],
permisos: {
  agente_codigo: ["leer", "escribir", "ejecutar", "borrar"],
  agente_lector: ["leer"],
  agente_admin: ["leer", "escribir", "ejecutar", "borrar"],
},
  denegaciones: {
    agente_codigo: { "ruta/config.txt": ["escribir", "borrar"] },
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

// Función de orden superior: recibe la regla de riesgo y la transformación del estado,
// y devuelve la "acción-función" del agente.
const crearAccion = (nombre, hayRiesgo, transformar) => (estado, tarea) => {
  const { agente, ruta } = tarea;

  if (!existe(estado, ruta) && nombre !== "escribir")
    return { resultado: ERROR_PERMISO, mensaje: `${ruta} no existe`, estado };

  if (!tienePermiso(estado, agente, nombre, ruta))
    return { resultado: ERROR_PERMISO, mensaje: `${agente} no puede ${nombre} ${ruta}`, estado };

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


// --- SIMULACIÓN ---

const tareas = [
  { accion: leer,     agente: "agente_codigo", ruta: "ruta/datos/reporte.csv" },
  { accion: escribir, agente: "agente_codigo", ruta: "ruta/config.txt", contenido: "puerto=9090" },
  { accion: escribir, agente: "agente_codigo", ruta: "ruta/datos/reporte.csv", contenido: "ventas,200" },
  { accion: borrar,   agente: "agente_codigo", ruta: "ruta/datos/clientes.db" },
  { accion: borrar,   agente: "agente_codigo", ruta: "ruta/datos/temporal.log" },
  { accion: ejecutar, agente: "agente_codigo", ruta: "ruta/scripts/limpieza.sh" },
  { accion: ejecutar, agente: "agente_codigo", ruta: "ruta/scripts/respaldo.sh" },
  { accion: borrar,   agente: "agente_lector", ruta: "ruta/datos/reporte.csv" },
];

// reduce encadena las tareas: cada una recibe el estado que dejó la anterior
const { estado: estadoFinal, bitacora } = tareas.reduce(
  ({ estado, bitacora }, { accion, ...tarea }) => {
    const r = accion(estado, tarea);
    return { estado: r.estado, bitacora: [...bitacora, `[${r.resultado}] ${r.mensaje}`] };
  },
  { estado: estadoInicial, bitacora: [] }
);

console.log("BITÁCORA DEL AGENTE");
bitacora.forEach((linea, i) => console.log(`${i + 1}. ${linea}`));

console.log("\nINMUTABILIDAD");
console.log("Archivos en el estado inicial:", Object.keys(estadoInicial.archivos).length);
console.log("Archivos en el estado final:  ", Object.keys(estadoFinal.archivos).length);
console.log("reporte.csv inicial:", estadoInicial.archivos["ruta/datos/reporte.csv"].contenido);
console.log("reporte.csv final:  ", estadoFinal.archivos["ruta/datos/reporte.csv"].contenido);
console.log("¿El estado inicial sigue congelado?", Object.isFrozen(estadoInicial.archivos));
console.log("\nPRUEBA COMPARATIVA 1");

const pruebaAdmin = escribir(estadoInicial, {agente: "agente_admin",ruta: "ruta/config.txt",contenido: "puerto=9090",});

console.log("Resultado:", pruebaAdmin.resultado);
console.log("Mensaje:", pruebaAdmin.mensaje);

console.log("\nPRUEBA COMPARATIVA 2");

const pruebaBorrarRespaldo = borrar(estadoInicial, {
  agente: "agente_codigo",
  ruta: "ruta/datos/reporte.csv",
});

console.log("Resultado:", pruebaBorrarRespaldo.resultado);
console.log("Mensaje:", pruebaBorrarRespaldo.mensaje);

console.log(
  "¿El archivo existe en el nuevo estado?",
  existe(pruebaBorrarRespaldo.estado, "ruta/datos/reporte.csv")
);

console.log(
  "¿El archivo sigue existiendo en el estado original?",
  existe(estadoInicial, "ruta/datos/reporte.csv")
);