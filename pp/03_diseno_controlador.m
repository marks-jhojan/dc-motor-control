%% 03_diseno_controlador.m
% PLANTILLA MODULAR PARA DISENO DE CONTROLADORES
%
% Controladores incluidos:
%   1. P, PI, PD, PID o PIDF mediante pidtune.
%   2. Compensador de adelanto.
%   3. Compensador de atraso.
%   4. Compensador adelanto-atraso.
%   5. Realimentacion de estados mediante ubicacion de polos.
%
% Requiere:
%   - G en el espacio de trabajo o en planta_actual.mat.
%   - Para realimentacion de estados, matrices A, B, C y D.
%
% Los parametros deben ajustarse segun Ts, Mp, Ess, estabilidad, margenes
% y polos deseados indicados en el examen.

clc;
close all;

%% ========================= CARGAR DATOS ================================
if ~exist('G', 'var')
    if isfile('planta_actual.mat')
        datos = load('planta_actual.mat');
        G = datos.G;

        if isfield(datos, 'A'); A = datos.A; end
        if isfield(datos, 'B'); B = datos.B; end
        if isfield(datos, 'C'); C = datos.C; end
        if isfield(datos, 'D'); D = datos.D; end
    else
        error(['No se encontro la planta. Ejecute primero ', ...
               '01_obtener_funcion_transferencia.m']);
    end
end

G = minreal(G);

%% ======================= SELECCION DEL CONTROL ========================
% Opciones:
%   'PID'
%   'ADELANTO'
%   'ATRASO'
%   'ADELANTO_ATRASO'
%   'ESTADOS'

TIPO_CONTROL = 'PID';

% Deje t = [] para seleccion automatica.
% Ejemplo: t = 0:0.001:2;
t = [];

% Realimentacion negativa unitaria para controles clasicos.
H = 1;

fprintf('\n============================================================\n');
fprintf('PLANTA UTILIZADA\n');
fprintf('============================================================\n');
G

%% ======================================================================
switch upper(TIPO_CONTROL)

    case 'PID'
        %% ======================= CONTROL PID ============================
        % TIPO_PID puede ser: 'P', 'PI', 'PD', 'PID' o 'PIDF'.
        TIPO_PID = 'PID';

        % Frecuencia de cruce deseada opcional.
        % wc = [] permite que MATLAB la seleccione.
        % Una wc mayor suele acelerar la respuesta, pero puede aumentar el
        % esfuerzo de control y la sensibilidad al ruido.
        wc = [];

        if isempty(wc)
            Controlador = pidtune(G, TIPO_PID);
        else
            Controlador = pidtune(G, TIPO_PID, wc);
        end

        fprintf('\nControlador obtenido con pidtune:\n');
        Controlador

        L = minreal(Controlador * G);
        T_controlado = minreal(feedback(L, H));

        resultados = local_mostrar_resultados( ...
            G, Controlador, L, T_controlado, t);

        save('controlador_actual.mat', 'TIPO_CONTROL', 'G', ...
             'Controlador', 'L', 'T_controlado', 'resultados');

    case 'ADELANTO'
        %% ================= COMPENSADOR DE ADELANTO =====================
        %
        %             s + z
        % C(s) = Kc * -----
        %             s + p
        %
        % Para un adelanto tipico: p > z > 0.
        % El cero esta en -z y el polo en -p.

        % ------------------------ EDITE AQUI -----------------------------
        Kc = 1;
        z = 10;
        p = 50;

        if ~(p > z && z > 0)
            warning(['Para un adelanto tipico se espera p > z > 0. ', ...
                     'Revise los parametros.']);
        end

        Controlador = Kc * tf([1, z], [1, p]);

        fprintf('\nCompensador de adelanto:\n');
        Controlador

        L = minreal(Controlador * G);
        T_controlado = minreal(feedback(L, H));

        resultados = local_mostrar_resultados( ...
            G, Controlador, L, T_controlado, t);

        save('controlador_actual.mat', 'TIPO_CONTROL', 'G', ...
             'Controlador', 'L', 'T_controlado', 'Kc', 'z', 'p', ...
             'resultados');

    case 'ATRASO'
        %% ================== COMPENSADOR DE ATRASO ======================
        %
        %             s + z
        % C(s) = Kc * -----
        %             s + p
        %
        % Para un atraso tipico: z > p > 0.
        % Suele mejorar el error estacionario, aunque puede volver mas
        % lenta la respuesta.

        % ------------------------ EDITE AQUI -----------------------------
        Kc = 1;
        z = 1;
        p = 0.1;

        if ~(z > p && p > 0)
            warning(['Para un atraso tipico se espera z > p > 0. ', ...
                     'Revise los parametros.']);
        end

        Controlador = Kc * tf([1, z], [1, p]);

        fprintf('\nCompensador de atraso:\n');
        Controlador

        L = minreal(Controlador * G);
        T_controlado = minreal(feedback(L, H));

        resultados = local_mostrar_resultados( ...
            G, Controlador, L, T_controlado, t);

        save('controlador_actual.mat', 'TIPO_CONTROL', 'G', ...
             'Controlador', 'L', 'T_controlado', 'Kc', 'z', 'p', ...
             'resultados');

    case 'ADELANTO_ATRASO'
        %% ============== COMPENSADOR ADELANTO-ATRASO ===================
        %
        %               s + z_ad       s + z_at
        % C(s) = Kc * ----------- * -----------
        %               s + p_ad       s + p_at
        %
        % Adelanto: p_ad > z_ad > 0
        % Atraso:   z_at > p_at > 0

        % ------------------------ EDITE AQUI -----------------------------
        Kc = 1;

        z_ad = 10;
        p_ad = 50;

        z_at = 1;
        p_at = 0.1;

        C_adelanto = tf([1, z_ad], [1, p_ad]);
        C_atraso = tf([1, z_at], [1, p_at]);
        Controlador = Kc * C_adelanto * C_atraso;

        fprintf('\nCompensador adelanto-atraso:\n');
        Controlador

        L = minreal(Controlador * G);
        T_controlado = minreal(feedback(L, H));

        resultados = local_mostrar_resultados( ...
            G, Controlador, L, T_controlado, t);

        save('controlador_actual.mat', 'TIPO_CONTROL', 'G', ...
             'Controlador', 'L', 'T_controlado', 'Kc', ...
             'z_ad', 'p_ad', 'z_at', 'p_at', 'resultados');

    case 'ESTADOS'
        %% ================ REALIMENTACION DE ESTADOS ===================
        % Ley de control:
        %   u = -Kest*x + Nbar*r
        %
        % Sistema controlado:
        %   x' = (A - B*Kest)x + B*Nbar*r
        %   y  = Cx + D*u
        %
        % Se requiere que (A,B) sea completamente controlable.

        if ~(exist('A', 'var') && exist('B', 'var') && ...
             exist('C', 'var') && exist('D', 'var'))

            if isfile('planta_actual.mat')
                datos = load('planta_actual.mat');

                if all(isfield(datos, {'A', 'B', 'C', 'D'}))
                    A = datos.A;
                    B = datos.B;
                    C = datos.C;
                    D = datos.D;
                else
                    error(['planta_actual.mat no contiene A, B, C y D. ', ...
                           'Defina las matrices o use el MODO 3 del ', ...
                           'archivo 01.']);
                end
            else
                error('No se encontraron las matrices A, B, C y D.');
            end
        end

        n = size(A, 1);
        matriz_controlabilidad = ctrb(A, B);
        rango_controlabilidad = rank(matriz_controlabilidad);

        fprintf('\nMatriz de controlabilidad:\n');
        disp(matriz_controlabilidad);
        fprintf('Rango de controlabilidad: %d de %d\n', ...
                rango_controlabilidad, n);

        if rango_controlabilidad < n
            error(['El sistema no es completamente controlable. ', ...
                   'No se pueden asignar arbitrariamente todos los polos.']);
        end

        % ----------- EDITE LOS POLOS DESEADOS DEL CONTROLADOR -----------
        % Debe haber exactamente n polos.
        % Ejemplo de tercer orden:
        polos_deseados = [-80, -90, -100];

        if numel(polos_deseados) ~= n
            error('Debe especificar exactamente %d polos deseados.', n);
        end

        Kest = place(A, B, polos_deseados);

        fprintf('\nGanancia de realimentacion de estados Kest:\n');
        disp(Kest);

        Acl = A - B*Kest;

        % Prefiltro para seguimiento de escalon en sistema SISO con D = 0:
        % Nbar = -1/[C*(A-BK)^(-1)*B]
        if isscalar(D) && abs(D) < 1e-12 && ...
           size(B, 2) == 1 && size(C, 1) == 1

            denominador_Nbar = -C * (Acl \ B);

            if abs(denominador_Nbar) < 1e-12
                warning(['No fue posible calcular un Nbar finito. ', ...
                         'Se usara Nbar = 1.']);
                Nbar = 1;
            else
                Nbar = 1 / denominador_Nbar;
            end
        else
            warning(['La formula automatica de Nbar esta preparada para ', ...
                     'SISO con D = 0. Se usara Nbar = 1.']);
            Nbar = 1;
        end

        fprintf('Prefiltro Nbar:\n');
        disp(Nbar);

        sistema_controlado = ss(Acl, B*Nbar, C, D);

        fprintf('\nPolos obtenidos de A-BK:\n');
        disp(eig(Acl));

        figure('Name', 'Respuesta con realimentacion de estados');
        if isempty(t)
            step(sistema_controlado);
        else
            step(sistema_controlado, t);
        end
        grid on;
        title('Respuesta al escalon con realimentacion de estados');

        try
            info_estados = stepinfo(sistema_controlado);
            fprintf('\nIndicadores temporales:\n');
            disp(info_estados);
        catch ME
            warning('No fue posible calcular stepinfo: %s', ME.message);
            info_estados = [];
        end

        estable_controlado = isstable(sistema_controlado);
        fprintf('Sistema estable: %s\n', local_si_no(estable_controlado));

        ganancia_dc = dcgain(sistema_controlado);
        fprintf('Ganancia DC: %.6g\n', ganancia_dc);

        if estable_controlado && isfinite(ganancia_dc)
            Ess = abs(1 - ganancia_dc);
            fprintf('Error de estado estable ante escalon: %.6g\n', Ess);
        else
            Ess = NaN;
        end

        % Observabilidad del par (A,C).
        matriz_observabilidad = obsv(A, C);
        rango_observabilidad = rank(matriz_observabilidad);

        fprintf('\nRango de observabilidad: %d de %d\n', ...
                rango_observabilidad, n);

        if rango_observabilidad == n
            fprintf(['El sistema es observable; todos los estados pueden ', ...
                     'reconstruirse mediante un observador.\n']);
        else
            fprintf('El sistema no es completamente observable.\n');
        end

        save('controlador_actual.mat', 'TIPO_CONTROL', 'A', 'B', 'C', ...
             'D', 'Kest', 'Nbar', 'sistema_controlado', ...
             'polos_deseados', 'matriz_controlabilidad', ...
             'rango_controlabilidad', 'matriz_observabilidad', ...
             'rango_observabilidad', 'info_estados', ...
             'estable_controlado', 'ganancia_dc', 'Ess');

    otherwise
        error(['TIPO_CONTROL no valido. Use PID, ADELANTO, ATRASO, ', ...
               'ADELANTO_ATRASO o ESTADOS.']);
end

fprintf('\nResultados guardados en controlador_actual.mat\n');

%% FUNCIONES LOCALES
function resultados = local_mostrar_resultados(G, Ccontrol, L, T, t)
% Presenta comparaciones y metricas para controladores clasicos.

    fprintf('\n============================================================\n');
    fprintf('LAZO ABIERTO COMPENSADO L(s) = C(s)G(s)\n');
    fprintf('============================================================\n');
    L

    fprintf('\n============================================================\n');
    fprintf('LAZO CERRADO CONTROLADO T(s)\n');
    fprintf('============================================================\n');
    T

    figure('Name', 'Comparacion sin control y con control');
    T_sin_control = feedback(G, 1);

    if isempty(t)
        step(T_sin_control, T);
    else
        step(T_sin_control, T, t);
    end

    grid on;
    legend('Sin controlador', 'Con controlador', 'Location', 'best');
    title('Comparacion de respuestas al escalon');

    % Transferencia desde referencia hasta la senal de control:
    % U/R = C/(1 + C*G).
    figure('Name', 'Esfuerzo del controlador');
    U_sobre_R = minreal(feedback(Ccontrol, G));

    if isempty(t)
        step(U_sobre_R);
    else
        step(U_sobre_R, t);
    end

    grid on;
    title('Esfuerzo de control u(t) ante escalon de referencia');

    figure('Name', 'Margenes del sistema compensado');
    margin(L);
    grid on;
    title('Margenes de estabilidad de C(s)G(s)');

    estable = isstable(T);
    fprintf('\nSistema controlado estable: %s\n', local_si_no(estable));

    try
        info = stepinfo(T);
        fprintf('\nIndicadores temporales del sistema controlado:\n');
        disp(info);

        fprintf('Ts: %.6g s\n', info.SettlingTime);
        fprintf('Mp: %.6g %%\n', info.Overshoot);
        fprintf('Tr: %.6g s\n', info.RiseTime);
    catch ME
        warning('No fue posible calcular stepinfo: %s', ME.message);
        info = [];
    end

    ganancia_dc = dcgain(T);
    fprintf('Ganancia DC: %.6g\n', ganancia_dc);

    if estable && isfinite(ganancia_dc)
        Ess = abs(1 - ganancia_dc);
        fprintf('Ess ante escalon unitario: %.6g\n', Ess);
    else
        Ess = NaN;
        fprintf('No se puede determinar Ess mediante dcgain.\n');
    end

    resultados = struct( ...
        'estable', estable, ...
        'info', info, ...
        'ganancia_dc', ganancia_dc, ...
        'Ess', Ess, ...
        'U_sobre_R', U_sobre_R);
end

function texto = local_si_no(valor)
    if valor
        texto = 'SI';
    else
        texto = 'NO';
    end
end
