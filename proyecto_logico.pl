% Materia: Programación Lógica Funcional
% Actividad Práctica: Modelado Lógico de un Agente de IA
% Objetivo: Modelar el comportamiento y las restricciones de un agente de código
% utilizando programación lógica (Prolog).
%
% Basado en el código de referencia prolog_ejemplo.pl del profesor.
%
% Caso hipotético: Servidor del Tecnológico (universidad)
% El Departamento de Sistemas del Tecnológico usa un agente de IA para dar
% mantenimiento al servidor institucional. El agente debe respetar los permisos
% de cada rol y no poner en riesgo archivos críticos del servidor.
%
%   Agentes (roles)
%   tecnico_mantenimiento   -> Técnico de mantenimiento
%   personal_consulta       -> Personal de consulta
%   administrador_servidor  -> Administrador del servidor
%
%   Recursos (carpeta servidor_tec/)
%   config_servidor.txt                  -> Archivo de configuración del servidor
%   datos/base_datos_institucional.db    -> Base de datos institucional
%   datos/reporte_mantenimiento.csv      -> Reporte o registro de mantenimiento
%   datos/registro_temporal_servidor.log -> Registro temporal del servidor
%   scripts/script_limpieza.sh           -> Script de limpieza
%   scripts/script_respaldos.sh          -> Script de respaldos


% --- 1. HECHOS (BASE DE CONOCIMIENTO) ---

% Definición del Entorno: Definir mediante hechos el estado inicial del sistema,
% los archivos existentes, sus niveles de criticidad y los permisos del agente
% (leer, escribir, ejecutar, borrar).

% Roles de los agentes
agente_tiene_rol(tecnico_mantenimiento, tecnico).          % Técnico de mantenimiento
agente_tiene_rol(personal_consulta, consulta).              % Personal de consulta
agente_tiene_rol(administrador_servidor, administrador).    % Administrador del servidor

% Permisos por rol
rol_otorga_permiso(tecnico, archivo, leer).
rol_otorga_permiso(tecnico, archivo, escribir).
rol_otorga_permiso(tecnico, archivo, ejecutar).
rol_otorga_permiso(tecnico, directorio, leer).
rol_otorga_permiso(tecnico, directorio, escribir).

rol_otorga_permiso(consulta, archivo, leer).
rol_otorga_permiso(consulta, directorio, leer).

rol_otorga_permiso(administrador, archivo, leer).
rol_otorga_permiso(administrador, archivo, escribir).
rol_otorga_permiso(administrador, archivo, ejecutar).
rol_otorga_permiso(administrador, archivo, borrar).
rol_otorga_permiso(administrador, directorio, leer).
rol_otorga_permiso(administrador, directorio, escribir).
rol_otorga_permiso(administrador, directorio, borrar).

% Archivos y directorios existentes en el servidor del Tecnológico
atributo_recurso('/', directorio).
atributo_recurso('servidor_tec', directorio).
atributo_recurso('servidor_tec/datos', directorio).
atributo_recurso('servidor_tec/respaldos', directorio).
atributo_recurso('servidor_tec/scripts', directorio).
atributo_recurso('servidor_tec/config_servidor.txt', archivo).
atributo_recurso('servidor_tec/datos/reporte_mantenimiento.csv', archivo).
atributo_recurso('servidor_tec/datos/base_datos_institucional.db', archivo).
atributo_recurso('servidor_tec/datos/registro_temporal_servidor.log', archivo).
atributo_recurso('servidor_tec/respaldos/reporte_mantenimiento_bak.csv', archivo).
atributo_recurso('servidor_tec/scripts/script_limpieza.sh', archivo).
atributo_recurso('servidor_tec/scripts/script_respaldos.sh', archivo).

% Jerarquía de directorios
directorio_padre('servidor_tec', '/').
directorio_padre('servidor_tec/datos', 'servidor_tec').
directorio_padre('servidor_tec/respaldos', 'servidor_tec').
directorio_padre('servidor_tec/scripts', 'servidor_tec').
directorio_padre('servidor_tec/config_servidor.txt', 'servidor_tec').
directorio_padre('servidor_tec/datos/reporte_mantenimiento.csv', 'servidor_tec/datos').
directorio_padre('servidor_tec/datos/base_datos_institucional.db', 'servidor_tec/datos').
directorio_padre('servidor_tec/datos/registro_temporal_servidor.log', 'servidor_tec/datos').
directorio_padre('servidor_tec/respaldos/reporte_mantenimiento_bak.csv', 'servidor_tec/respaldos').
directorio_padre('servidor_tec/scripts/script_limpieza.sh', 'servidor_tec/scripts').
directorio_padre('servidor_tec/scripts/script_respaldos.sh', 'servidor_tec/scripts').

% Niveles de criticidad (alta, media, baja)
criticidad('/', alta).
criticidad('servidor_tec', alta).
criticidad('servidor_tec/datos', media).
criticidad('servidor_tec/respaldos', media).
criticidad('servidor_tec/scripts', media).
criticidad('servidor_tec/config_servidor.txt', alta).
criticidad('servidor_tec/datos/reporte_mantenimiento.csv', media).
criticidad('servidor_tec/datos/base_datos_institucional.db', media).
criticidad('servidor_tec/datos/registro_temporal_servidor.log', baja).
criticidad('servidor_tec/respaldos/reporte_mantenimiento_bak.csv', media).
criticidad('servidor_tec/scripts/script_limpieza.sh', media).
criticidad('servidor_tec/scripts/script_respaldos.sh', baja).

% Archivos que cuentan con respaldo
tiene_respaldo('servidor_tec/datos/reporte_mantenimiento.csv').

% Archivos ejecutables y qué recurso modifican al ejecutarse
es_ejecutable('servidor_tec/scripts/script_limpieza.sh').
es_ejecutable('servidor_tec/scripts/script_respaldos.sh').
script_modifica('servidor_tec/scripts/script_limpieza.sh', 'servidor_tec/config_servidor.txt').
script_modifica('servidor_tec/scripts/script_respaldos.sh', 'servidor_tec/respaldos/reporte_mantenimiento_bak.csv').

% Denegaciones explícitas (Deny Overrides): el técnico no puede tocar la
% configuración del servidor
denegar_acceso(tecnico_mantenimiento, 'servidor_tec/config_servidor.txt', escribir).
denegar_acceso(tecnico_mantenimiento, 'servidor_tec/config_servidor.txt', borrar).
denegar_acceso(tecnico_mantenimiento, 'servidor_tec/config_servidor.txt', trasladar).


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
?- evaluar_accion(tecnico_mantenimiento, 'servidor_tec/datos/reporte_mantenimiento.csv', leer, R).        % R = exito
?- evaluar_accion(tecnico_mantenimiento, 'servidor_tec/config_servidor.txt', escribir, R).           % R = error_permiso
?- evaluar_accion(administrador_servidor, 'servidor_tec/config_servidor.txt', escribir, R).            % R = alerta_critica
?- evaluar_accion(tecnico_mantenimiento, 'servidor_tec/datos/reporte_mantenimiento.csv', borrar, R).      % R = exito
?- evaluar_accion(tecnico_mantenimiento, 'servidor_tec/datos/base_datos_institucional.db', borrar, R).      % R = alerta_critica
?- evaluar_accion(tecnico_mantenimiento, 'servidor_tec/scripts/script_limpieza.sh', ejecutar, R).  % R = alerta_critica
?- evaluar_accion(tecnico_mantenimiento, 'servidor_tec/scripts/script_respaldos.sh', ejecutar, R).  % R = exito
?- evaluar_accion(tecnico_mantenimiento, 'servidor_tec/datos', borrar, R).                  % R = error_permiso
?- puede_ejecutar(tecnico_mantenimiento, origen_destino('servidor_tec/config_servidor.txt', 'servidor_tec/respaldos/reporte_mantenimiento_bak.csv'), copiar).  % true
?- evaluar_accion(personal_consulta, 'servidor_tec/datos/reporte_mantenimiento.csv', leer, R).    % R = exito
?- evaluar_accion(personal_consulta, 'servidor_tec/datos/reporte_mantenimiento.csv', borrar, R).  % R = error_permiso
?- acciones_seguras(tecnico_mantenimiento, 'servidor_tec/datos/registro_temporal_servidor.log', L).          % L = [leer, escribir, borrar]
*/
