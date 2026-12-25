%% 01_obtener_funcion_transferencia.m
% PLANTILLA GENERAL PARA OBTENER UNA FUNCION DE TRANSFERENCIA
%
% Modos disponibles:
%   1 = desde una o varias ecuaciones en Laplace mediante solve()
%   2 = desde numerador y denominador conocidos
%   3 = desde matrices A, B, C y D
%
% Para obtener una funcion de transferencia se consideran condiciones
% iniciales iguales a cero. El MODO 1 requiere Symbolic Math Toolbox.
%
% Flujo recomendado:
%   1. Ejecutar este archivo.
%   2. Ejecutar 02_analisis_general.m.
%   3. Ejecutar 03_diseno_controlador.m.

clear;
clc;
close all;

%% ======================= SELECCION DEL MODO ============================
% Elija 1, 2 o 3.
MODO = 1;

%% ======================================================================
switch MODO

    case 1
        %% MODO 1: UNA O VARIAS ECUACIONES EN LAPLACE
        %
        % PASOS:
        % 1. Declare s, parametros, entrada, salida y variables internas.
        % 2. Escriba las ecuaciones transformadas a Laplace.
        % 3. Indique las variables que MATLAB debe despejar.
        % 4. Divida la salida resuelta para la entrada.
        % 5. Sustituya los valores numericos del enunciado.
        %
        % EJEMPLO ACTIVO: motor DC
        %   J*theta'' + b*theta' = K*i
        %   L*i' + R*i = V - K*theta'
        %
        % En Laplace, con condiciones iniciales cero:
        %   (J*s^2 + b*s)*Theta = K*I
        %   (L*s + R)*I = V - K*s*Theta

        syms s J b K L R real
        syms Theta I V

        % -------- EDITE LAS ECUACIONES DEL EJERCICIO AQUI --------------
        eq1 = (J*s^2 + b*s)*Theta == K*I;
        eq2 = (L*s + R)*I == V - K*s*Theta;

        ecuaciones = [eq1, eq2];

        % Incluya la salida y todas las variables internas.
        variables_desconocidas = [Theta, I];

        % Entrada y salida elegidas.
        entrada = V;
        nombre_salida = 'Theta';

        % -------------------- SOLUCION SIMBOLICA -------------------------
        solucion = solve(ecuaciones, variables_desconocidas, ...
                         'ReturnConditions', false);

        % Cambie solucion.Theta cuando la salida tenga otro nombre.
        salida_resuelta = solucion.Theta;

        G_simbolica = simplify(salida_resuelta / entrada);
        G_simbolica = collect(G_simbolica, s);

        fprintf('\n============================================================\n');
        fprintf('FUNCION DE TRANSFERENCIA SIMBOLICA: %s(s)/Entrada(s)\n', ...
                nombre_salida);
        fprintf('============================================================\n');
        pretty(G_simbolica)

        [num_sym, den_sym] = numden(G_simbolica);
        num_sym = expand(num_sym);
        den_sym = expand(den_sym);

        fprintf('\nNumerador simbolico:\n');
        pretty(num_sym)
        fprintf('\nDenominador simbolico:\n');
        pretty(den_sym)

        % -------- COLOQUE LOS PARAMETROS NUMERICOS DEL ENUNCIADO --------
        % Estos valores son SOLO DE EJEMPLO para probar la plantilla.
        valores_parametros = [J,      b,      K,      L,      R];
        valores_numericos  = [0.01,   0.1,    0.01,   0.5,    1];

        G_num = subs(G_simbolica, valores_parametros, valores_numericos);
        [num_sym_num, den_sym_num] = numden(G_num);

        num = double(sym2poly(expand(num_sym_num)));
        den = double(sym2poly(expand(den_sym_num)));

        num = local_limpiar_coeficientes(num);
        den = local_limpiar_coeficientes(den);

        G = minreal(tf(num, den));

        fprintf('\n============================================================\n');
        fprintf('PLANTA NUMERICA G(s)\n');
        fprintf('============================================================\n');
        G

        % Comprobacion opcional con estados fisicos del motor DC.
        % Comente esta seccion cuando trabaje con otro sistema.
        Jn = valores_numericos(1);
        bn = valores_numericos(2);
        Kn = valores_numericos(3);
        Ln = valores_numericos(4);
        Rn = valores_numericos(5);

        A = [0, 1, 0;
             0, -bn/Jn, Kn/Jn;
             0, -Kn/Ln, -Rn/Ln];

        B = [0;
             0;
             1/Ln];

        C = [1, 0, 0];
        D = 0;

        sistema_estados = ss(A, B, C, D);
        G_desde_estados = minreal(tf(sistema_estados));

        fprintf('\nComprobacion mediante A, B, C y D:\n');
        G_desde_estados

        diferencia = minreal(G - G_desde_estados);
        fprintf('\nDiferencia entre ambos modelos, idealmente cero:\n');
        diferencia

    case 2
        %% MODO 2: NUMERADOR Y DENOMINADOR CONOCIDOS
        % Escriba coeficientes en potencias descendentes de s.
        % Ejemplo: 5/(s^2 + 4s + 5)

        % ------------------------ EDITE AQUI -----------------------------
        num = [5];
        den = [1, 4, 5];

        G = minreal(tf(num, den));

        fprintf('\n============================================================\n');
        fprintf('PLANTA G(s) DESDE NUMERADOR Y DENOMINADOR\n');
        fprintf('============================================================\n');
        G

    case 3
        %% MODO 3: MATRICES A, B, C Y D CONOCIDAS
        % Para un sistema SISO, B suele ser columna, C fila y D escalar.

        % ------------------------ EDITE AQUI -----------------------------
        A = [0, 1;
            -5, -4];

        B = [0;
             1];

        C = [1, 0];
        D = 0;

        sistema_estados = ss(A, B, C, D);
        G = minreal(tf(sistema_estados));

        fprintf('\n============================================================\n');
        fprintf('MODELO EN ESPACIO DE ESTADOS\n');
        fprintf('============================================================\n');
        sistema_estados

        fprintf('\nFuncion de transferencia equivalente:\n');
        G

    otherwise
        error('MODO no valido. Use 1, 2 o 3.');
end

%% GUARDAR RESULTADOS PARA LOS SIGUIENTES ARCHIVOS
save('planta_actual.mat', 'G');

if exist('A', 'var') && exist('B', 'var') && ...
   exist('C', 'var') && exist('D', 'var')
    save('planta_actual.mat', 'A', 'B', 'C', 'D', '-append');
end

fprintf('\nLa planta fue guardada en planta_actual.mat\n');
fprintf('Ahora puede ejecutar 02_analisis_general.m\n');

%% FUNCION LOCAL
function coef = local_limpiar_coeficientes(coef)
% Elimina coeficientes iniciales practicamente nulos.
    tolerancia = 1e-12;
    coef(abs(coef) < tolerancia) = 0;

    while numel(coef) > 1 && coef(1) == 0
        coef(1) = [];
    end
end
