// Pruebas de la parte funcional
// Ejecutar con: node pruebas_funcional.js

const {
  estadoInicial, leer, escribir, borrar, ejecutar,
  EXITO, ERROR_PERMISO, ALERTA_CRITICA,
} = require("./proyecto_funcional.js");

// Cada caso: descripción, acción, tarea y resultado esperado
const casos = [
  ["Personal de consulta lee el reporte de mantenimiento",                leer,     { agente: "personal_consulta", ruta: "servidor_tec/datos/reporte_mantenimiento.csv" }, EXITO],
  ["Personal de consulta intenta escribir el reporte",   escribir, { agente: "personal_consulta", ruta: "servidor_tec/datos/reporte_mantenimiento.csv", contenido: "x" }, ERROR_PERMISO],
  ["Técnico lee la configuración del servidor", leer,     { agente: "tecnico_mantenimiento", ruta: "servidor_tec/config_servidor.txt" }, EXITO],
  ["Técnico borra la configuración (prohibido)",   borrar,   { agente: "tecnico_mantenimiento", ruta: "servidor_tec/config_servidor.txt" }, ERROR_PERMISO],
  ["Técnico lee un archivo que no existe",   leer,     { agente: "tecnico_mantenimiento", ruta: "servidor_tec/inexistente.txt" }, ERROR_PERMISO],
  ["Técnico crea un aviso de mantenimiento",          escribir, { agente: "tecnico_mantenimiento", ruta: "servidor_tec/datos/aviso_mantenimiento.txt", contenido: "hola" }, EXITO],
  ["Técnico borra el reporte (tiene respaldo)", borrar, { agente: "tecnico_mantenimiento", ruta: "servidor_tec/datos/reporte_mantenimiento.csv" }, EXITO],
  ["Técnico borra la BD institucional (sin respaldo)", borrar, { agente: "tecnico_mantenimiento", ruta: "servidor_tec/datos/base_datos_institucional.db" }, ALERTA_CRITICA],
  ["Técnico edita el script de limpieza",    escribir, { agente: "tecnico_mantenimiento", ruta: "servidor_tec/scripts/script_limpieza.sh", contenido: "echo" }, EXITO],
  ["Técnico ejecuta limpieza (toca la config)", ejecutar, { agente: "tecnico_mantenimiento", ruta: "servidor_tec/scripts/script_limpieza.sh" }, ALERTA_CRITICA],
  ["Técnico ejecuta el script de respaldos",            ejecutar, { agente: "tecnico_mantenimiento", ruta: "servidor_tec/scripts/script_respaldos.sh" }, EXITO],
  ["Técnico ejecuta el registro temporal (no es script)", ejecutar, { agente: "tecnico_mantenimiento", ruta: "servidor_tec/datos/registro_temporal_servidor.log" }, ERROR_PERMISO],
  ["Usuario desconocido lee el reporte",    leer,     { agente: "usuario_desconocido", ruta: "servidor_tec/datos/reporte_mantenimiento.csv" }, ERROR_PERMISO],
];

let bien = 0;
casos.forEach(([descripcion, accion, tarea, esperado], i) => {
  const { resultado } = accion(estadoInicial, tarea);
  const ok = resultado === esperado;
  if (ok) bien++;
  console.log(`${ok ? "OK   " : "FALLA"} ${i + 1}. ${descripcion} -> ${resultado}`);
});

// Prueba de inmutabilidad: borrar crea un estado nuevo y deja intacto el original
const r = borrar(estadoInicial, { agente: "tecnico_mantenimiento", ruta: "servidor_tec/datos/registro_temporal_servidor.log" });
const intacto = "servidor_tec/datos/registro_temporal_servidor.log" in estadoInicial.archivos;
const borradoEnNuevo = !("servidor_tec/datos/registro_temporal_servidor.log" in r.estado.archivos);
const okInmutable = intacto && borradoEnNuevo && r.estado !== estadoInicial;
if (okInmutable) bien++;
console.log(`${okInmutable ? "OK   " : "FALLA"} 14. Borrar no modifica el estado original`);

// Prueba de congelado: intentar modificar el estado a la fuerza no cambia nada
estadoInicial.archivos["hackeo.txt"] = { criticidad: "baja" };
const okCongelado = !("hackeo.txt" in estadoInicial.archivos);
if (okCongelado) bien++;
console.log(`${okCongelado ? "OK   " : "FALLA"} 15. El estado congelado no se puede modificar`);

// Prueba de secuencia: borrar dos veces el mismo archivo
const paso1 = borrar(estadoInicial, { agente: "tecnico_mantenimiento", ruta: "servidor_tec/datos/registro_temporal_servidor.log" });
const paso2 = borrar(paso1.estado, { agente: "tecnico_mantenimiento", ruta: "servidor_tec/datos/registro_temporal_servidor.log" });
const okSecuencia = paso1.resultado === EXITO && paso2.resultado === ERROR_PERMISO;
if (okSecuencia) bien++;
console.log(`${okSecuencia ? "OK   " : "FALLA"} 16. Borrar dos veces: la segunda ya no existe -> ${paso2.resultado}`);

console.log(`\n${bien} de ${casos.length + 3} pruebas correctas`);
