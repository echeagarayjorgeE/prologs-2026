% Pruebas de la parte lógica
% Ejecutar con: swipl pruebas_logico.pl
% y después escribir:  correr_pruebas.

:- consult(proyecto_logico).

% caso_valor(Numero, Descripcion, Consulta, Variable, ValorEsperado)
caso_valor(1, 'Tecnico lee el reporte de mantenimiento',
    evaluar_accion(tecnico_mantenimiento, 'servidor_tec/datos/reporte_mantenimiento.csv', leer, R), R, exito).
caso_valor(2, 'Tecnico lee la configuracion del servidor',
    evaluar_accion(tecnico_mantenimiento, 'servidor_tec/config_servidor.txt', leer, R), R, exito).
caso_valor(3, 'Tecnico escribe la configuracion (prohibido)',
    evaluar_accion(tecnico_mantenimiento, 'servidor_tec/config_servidor.txt', escribir, R), R, error_permiso).
caso_valor(4, 'Administrador escribe la configuracion (critico)',
    evaluar_accion(administrador_servidor, 'servidor_tec/config_servidor.txt', escribir, R), R, alerta_critica).
caso_valor(5, 'Tecnico escribe el registro temporal (baja)',
    evaluar_accion(tecnico_mantenimiento, 'servidor_tec/datos/registro_temporal_servidor.log', escribir, R), R, exito).
caso_valor(6, 'Tecnico borra el reporte (tiene respaldo)',
    evaluar_accion(tecnico_mantenimiento, 'servidor_tec/datos/reporte_mantenimiento.csv', borrar, R), R, exito).
caso_valor(7, 'Tecnico borra la BD institucional (sin respaldo)',
    evaluar_accion(tecnico_mantenimiento, 'servidor_tec/datos/base_datos_institucional.db', borrar, R), R, alerta_critica).
caso_valor(8, 'Administrador borra la BD institucional (sin respaldo)',
    evaluar_accion(administrador_servidor, 'servidor_tec/datos/base_datos_institucional.db', borrar, R), R, alerta_critica).
caso_valor(9, 'Tecnico borra la carpeta de datos',
    evaluar_accion(tecnico_mantenimiento, 'servidor_tec/datos', borrar, R), R, error_permiso).
caso_valor(10, 'Administrador borra la carpeta de datos (media)',
    evaluar_accion(administrador_servidor, 'servidor_tec/datos', borrar, R), R, exito).
caso_valor(11, 'Administrador borra la carpeta del servidor (critico)',
    evaluar_accion(administrador_servidor, 'servidor_tec', borrar, R), R, alerta_critica).
caso_valor(12, 'Tecnico escribe en la carpeta del servidor (critico)',
    evaluar_accion(tecnico_mantenimiento, 'servidor_tec', escribir, R), R, alerta_critica).
caso_valor(13, 'Tecnico ejecuta el script de limpieza (toca la config)',
    evaluar_accion(tecnico_mantenimiento, 'servidor_tec/scripts/script_limpieza.sh', ejecutar, R), R, alerta_critica).
caso_valor(14, 'Tecnico ejecuta el script de respaldos',
    evaluar_accion(tecnico_mantenimiento, 'servidor_tec/scripts/script_respaldos.sh', ejecutar, R), R, exito).
caso_valor(15, 'Tecnico ejecuta el reporte (no es script)',
    evaluar_accion(tecnico_mantenimiento, 'servidor_tec/datos/reporte_mantenimiento.csv', ejecutar, R), R, error_permiso).
caso_valor(16, 'Archivo que no existe',
    evaluar_accion(tecnico_mantenimiento, 'servidor_tec/inexistente.txt', leer, R), R, error_permiso).
caso_valor(17, 'Usuario desconocido (sin rol)',
    evaluar_accion(usuario_desconocido, 'servidor_tec/datos/reporte_mantenimiento.csv', leer, R), R, error_permiso).
caso_valor(18, 'Acciones seguras del administrador sobre la configuracion',
    acciones_seguras(administrador_servidor, 'servidor_tec/config_servidor.txt', L), L, [leer]).
caso_valor(19, 'Acciones seguras del tecnico sobre el script de respaldos',
    acciones_seguras(tecnico_mantenimiento, 'servidor_tec/scripts/script_respaldos.sh', L), L, [leer, escribir, ejecutar, borrar]).
caso_valor(20, 'Archivos que el tecnico no puede borrar sin alerta',
    findall(A, (atributo_recurso(A, archivo),
                evaluar_accion(tecnico_mantenimiento, A, borrar, alerta_critica)), L),
    L, ['servidor_tec/datos/base_datos_institucional.db', 'servidor_tec/respaldos/reporte_mantenimiento_bak.csv', 'servidor_tec/scripts/script_limpieza.sh']).

caso_valor(21, 'Personal de consulta lee el reporte',
    evaluar_accion(personal_consulta, 'servidor_tec/datos/reporte_mantenimiento.csv', leer, R), R, exito).
caso_valor(22, 'Personal de consulta intenta borrar el reporte',
    evaluar_accion(personal_consulta, 'servidor_tec/datos/reporte_mantenimiento.csv', borrar, R), R, error_permiso).
caso_valor(23, 'Personal de consulta intenta escribir la BD institucional',
    evaluar_accion(personal_consulta, 'servidor_tec/datos/base_datos_institucional.db', escribir, R), R, error_permiso).

% caso_bool(Numero, Descripcion, Consulta, true o false)
caso_bool(24, 'Copiar la configuracion a respaldos',
    puede_ejecutar(tecnico_mantenimiento, origen_destino('servidor_tec/config_servidor.txt', 'servidor_tec/respaldos/reporte_mantenimiento_bak.csv'), copiar), true).
caso_bool(25, 'Trasladar la configuracion (prohibido)',
    puede_ejecutar(tecnico_mantenimiento, origen_destino('servidor_tec/config_servidor.txt', 'servidor_tec/respaldos/reporte_mantenimiento_bak.csv'), trasladar), false).
caso_bool(26, 'Trasladar el reporte a respaldos',
    puede_ejecutar(tecnico_mantenimiento, origen_destino('servidor_tec/datos/reporte_mantenimiento.csv', 'servidor_tec/respaldos/reporte_mantenimiento_bak.csv'), trasladar), true).

correr_pruebas :-
    forall(caso_valor(N, D, Consulta, Var, Esperado),
           (   once(Consulta), Var == Esperado
           ->  format("OK    ~w. ~w~n", [N, D])
           ;   format("FALLA ~w. ~w (obtenido: ~w, esperado: ~w)~n", [N, D, Var, Esperado])
           )),
    forall(caso_bool(N, D, Consulta, Esperado),
           (   ( once(Consulta) -> Obtenido = true ; Obtenido = false ),
               (   Obtenido == Esperado
               ->  format("OK    ~w. ~w~n", [N, D])
               ;   format("FALLA ~w. ~w (obtenido: ~w, esperado: ~w)~n", [N, D, Obtenido, Esperado])
               )
           )).
