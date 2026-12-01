# Modelado Lógico y Funcional de un Agente de IA

Proyecto final de **Programación Lógica Funcional** — Instituto Tecnológico de Tepic.

Integrantes: Durán Castañeda Luis, Echeagaray Ortiz Jorge Emilio, Rivera González Kevin, Silva Herrera Jorge Erick.

## Archivos

- `proyecto_logico.pl`: modelo lógico en Prolog (hechos, reglas y consultas).
- `proyecto_funcional.js`: modelo funcional en JavaScript (estado inmutable y funciones puras de orden superior).

## Cómo ejecutar

Parte lógica (SWI-Prolog):

```
swipl proyecto_logico.pl
?- evaluar_accion(administrador_servidor, 'servidor_tec/config_servidor.txt', escribir, R).
```

Parte funcional (Node.js):

```
node proyecto_funcional.js
```

Cada acción devuelve uno de tres resultados: Éxito, Error de Permiso o Alerta Crítica.
