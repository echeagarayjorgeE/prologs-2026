% Materia: Programación Lógica Funcional
% Actividad Práctica: Modelado Lógico de un Agente de IA
% Objetivo: Modelar el comportamiento y las restricciones de un agente de código
% utilizando programación lógica (Prolog).
%
% Basado en el código de referencia prolog_ejemplo.pl del profesor.


% --- 1. HECHOS (BASE DE CONOCIMIENTO) ---

% Definición del Entorno: Definir mediante hechos el estado inicial del sistema,
% los archivos existentes, sus niveles de criticidad y los permisos del agente
% (leer, escribir, ejecutar, borrar).

% Roles de los agentes
agente_tiene_rol(agente_codigo, usuario_operativo).
agente_tiene_rol(agente_admin, administrador).

% Permisos por rol
rol_otorga_permiso(usuario_operativo, archivo, leer).
rol_otorga_permiso(usuario_operativo, archivo, escribir).
rol_otorga_permiso(usuario_operativo, archivo, ejecutar).
rol_otorga_permiso(usuario_operativo, directorio, leer).
rol_otorga_permiso(usuario_operativo, directorio, escribir).

rol_otorga_permiso(administrador, archivo, leer).
rol_otorga_permiso(administrador, archivo, escribir).
rol_otorga_permiso(administrador, archivo, ejecutar).
rol_otorga_permiso(administrador, archivo, borrar).
rol_otorga_permiso(administrador, directorio, leer).
rol_otorga_permiso(administrador, directorio, escribir).
rol_otorga_permiso(administrador, directorio, borrar).

% Archivos y directorios existentes
atributo_recurso('/', directorio).
atributo_recurso('ruta', directorio).
atributo_recurso('ruta/datos', directorio).
atributo_recurso('ruta/backup', directorio).
atributo_recurso('ruta/scripts', directorio).
atributo_recurso('ruta/config.txt', archivo).
atributo_recurso('ruta/datos/reporte.csv', archivo).
atributo_recurso('ruta/datos/clientes.db', archivo).
atributo_recurso('ruta/datos/temporal.log', archivo).
atributo_recurso('ruta/backup/reporte_bak.csv', archivo).
atributo_recurso('ruta/scripts/limpieza.sh', archivo).
atributo_recurso('ruta/scripts/respaldo.sh', archivo).

% Jerarquía de directorios
directorio_padre('ruta', '/').
directorio_padre('ruta/datos', 'ruta').
directorio_padre('ruta/backup', 'ruta').
directorio_padre('ruta/scripts', 'ruta').
directorio_padre('ruta/config.txt', 'ruta').
directorio_padre('ruta/datos/reporte.csv', 'ruta/datos').
directorio_padre('ruta/datos/clientes.db', 'ruta/datos').
directorio_padre('ruta/datos/temporal.log', 'ruta/datos').
directorio_padre('ruta/backup/reporte_bak.csv', 'ruta/backup').
directorio_padre('ruta/scripts/limpieza.sh', 'ruta/scripts').
directorio_padre('ruta/scripts/respaldo.sh', 'ruta/scripts').

% Niveles de criticidad (alta, media, baja)
criticidad('/', alta).
criticidad('ruta', alta).
criticidad('ruta/datos', media).
criticidad('ruta/backup', media).
criticidad('ruta/scripts', media).
criticidad('ruta/config.txt', alta).
criticidad('ruta/datos/reporte.csv', media).
criticidad('ruta/datos/clientes.db', media).
criticidad('ruta/datos/temporal.log', baja).
criticidad('ruta/backup/reporte_bak.csv', media).
criticidad('ruta/scripts/limpieza.sh', media).
criticidad('ruta/scripts/respaldo.sh', baja).

% Archivos que cuentan con respaldo
tiene_respaldo('ruta/datos/reporte.csv').

% Archivos ejecutables y qué recurso modifican al ejecutarse
es_ejecutable('ruta/scripts/limpieza.sh').
es_ejecutable('ruta/scripts/respaldo.sh').
script_modifica('ruta/scripts/limpieza.sh', 'ruta/config.txt').
script_modifica('ruta/scripts/respaldo.sh', 'ruta/backup/reporte_bak.csv').

% Denegaciones explícitas (Deny Overrides)
denegar_acceso(agente_codigo, 'ruta/config.txt', escribir).
denegar_acceso(agente_codigo, 'ruta/config.txt', borrar).
denegar_acceso(agente_codigo, 'ruta/config.txt', trasladar).


% --- 2. REGLAS DE INFERENCIA ---

% Cambio de Paradigma: El agente no recibirá instrucciones secuenciales paso a paso.
% En su lugar, se programará un motor lógico a través de reglas. Este motor evaluará
% las condiciones del sistema para deducir las implicaciones de cualquier acción
% (por ejemplo, si altera el sistema o genera un riesgo de seguridad).

% Permiso base con verificación negativa prioritaria
permiso_base(Agente, Recurso, Accion) :-
    \+ denegar_acceso(Agente, Recurso, Accion),
    atributo_recurso(Recurso, Tipo),
    agente_tiene_rol(Agente, Rol),
    rol_otorga_permiso(Rol, Tipo, Accion).

% Lectura
puede_ejecutar(Agente, Recurso, leer) :-
    permiso_base(Agente, Recurso, leer).

% Escritura (archivo o directorio)
puede_ejecutar(Agente, Recurso, escribir) :-
    atributo_recurso(Recurso, archivo),
    permiso_base(Agente, Recurso, escribir).

puede_ejecutar(Agente, Recurso, escribir) :-
    atributo_recurso(Recurso, directorio),
    permiso_base(Agente, Recurso, escribir),
    directorio_padre(Recurso, Padre),
    permiso_base(Agente, Padre, escribir).

% Ejecución (solo archivos ejecutables)
puede_ejecutar(Agente, Recurso, ejecutar) :-
    es_ejecutable(Recurso),
    permiso_base(Agente, Recurso, ejecutar).

% Borrado (archivo requiere escritura en padre; directorio requiere permiso explícito)
puede_ejecutar(Agente, Recurso, borrar) :-
    \+ denegar_acceso(Agente, Recurso, borrar),
    atributo_recurso(Recurso, archivo),
    directorio_padre(Recurso, Padre),
    permiso_base(Agente, Padre, escribir).

puede_ejecutar(Agente, Recurso, borrar) :-
    atributo_recurso(Recurso, directorio),
    permiso_base(Agente, Recurso, borrar).

% Copia (lectura en origen + escritura en padre del destino)
puede_ejecutar(Agente, origen_destino(Rs, Rd), copiar) :-
    \+ denegar_acceso(Agente, Rs, copiar),
    \+ denegar_acceso(Agente, Rd, copiar),
    permiso_base(Agente, Rs, leer),
    directorio_padre(Rd, PadreDestino),
    permiso_base(Agente, PadreDestino, escribir).

% Traslado (lectura/escritura en padre del origen + escritura en padre del destino)
puede_ejecutar(Agente, origen_destino(Rs, Rd), trasladar) :-
    \+ denegar_acceso(Agente, Rs, trasladar),
    \+ denegar_acceso(Agente, Rd, trasladar),
    directorio_padre(Rs, PadreOrigen),
    permiso_base(Agente, PadreOrigen, leer),
    permiso_base(Agente, PadreOrigen, escribir),
    permiso_base(Agente, Rs, leer),
    directorio_padre(Rd, PadreDestino),
    permiso_base(Agente, PadreDestino, escribir).

% Deducción de consecuencias: acciones que alteran el sistema
altera_sistema(escribir).
altera_sistema(borrar).
altera_sistema(trasladar).
altera_sistema(ejecutar).

% Riesgo 1: alterar un recurso de criticidad alta
riesgo_seguridad(Recurso, Accion) :-
    altera_sistema(Accion),
    criticidad(Recurso, alta).

% Riesgo 2: borrar un archivo importante que no tiene respaldo
riesgo_seguridad(Recurso, borrar) :-
    atributo_recurso(Recurso, archivo),
    \+ criticidad(Recurso, baja),
    \+ tiene_respaldo(Recurso).

% Riesgo 3: ejecutar un script que modifica un recurso de criticidad alta
riesgo_seguridad(Recurso, ejecutar) :-
    script_modifica(Recurso, Objetivo),
    criticidad(Objetivo, alta).

% Motor de decisión: primero permisos, después consecuencias
evaluar_accion(Agente, Recurso, Accion, Resultado) :-
    (   \+ puede_ejecutar(Agente, Recurso, Accion)
    ->  Resultado = error_permiso
    ;   riesgo_seguridad(Recurso, Accion)
    ->  Resultado = alerta_critica
    ;   Resultado = exito
    ).

% Lista de acciones que el agente puede realizar sin riesgo sobre un recurso
acciones_seguras(Agente, Recurso, Lista) :-
    findall(Accion,
            ( member(Accion, [leer, escribir, ejecutar, borrar]),
              evaluar_accion(Agente, Recurso, Accion, exito) ),
            Lista).


% --- 3. CONSULTAS (SIMULACIÓN) ---

% Simulación: Mediante consultas (queries) en Prolog, se simulará que el agente recibe
% la intención de realizar una actividad. El motor lógico verificará y responderá si el
% agente tiene permitido actuar o si la acción debe bloquearse debido a sus
% consecuencias deducidas.

/*
?- evaluar_accion(agente_codigo, 'ruta/datos/reporte.csv', leer, R).        % R = exito
?- evaluar_accion(agente_codigo, 'ruta/config.txt', escribir, R).           % R = error_permiso
?- evaluar_accion(agente_admin, 'ruta/config.txt', escribir, R).            % R = alerta_critica
?- evaluar_accion(agente_codigo, 'ruta/datos/reporte.csv', borrar, R).      % R = exito
?- evaluar_accion(agente_codigo, 'ruta/datos/clientes.db', borrar, R).      % R = alerta_critica
?- evaluar_accion(agente_codigo, 'ruta/scripts/limpieza.sh', ejecutar, R).  % R = alerta_critica
?- evaluar_accion(agente_codigo, 'ruta/scripts/respaldo.sh', ejecutar, R).  % R = exito
?- evaluar_accion(agente_codigo, 'ruta/datos', borrar, R).                  % R = error_permiso
?- puede_ejecutar(agente_codigo, origen_destino('ruta/config.txt', 'ruta/backup/reporte_bak.csv'), copiar).  % true
?- acciones_seguras(agente_codigo, 'ruta/datos/temporal.log', L).          % L = [leer, escribir, borrar]
*/
