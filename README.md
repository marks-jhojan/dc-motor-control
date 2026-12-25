# Control de un motor DC en MATLAB

Prácticas de Sistemas de Control sobre velocidad y posición de un motor de corriente continua.

- `plantaEspacioEstados.m`, `cLeadLagPlanta.m`, `discretizarPlanta.m`, `Bode_Planta.m`: planta G(s) = 11,42 / (0,146 s² + s) con espacio de estados, compensador adelanto-atraso y control discreto.
- `velocidad_motor_DC.m`, `ejercicio.m`: control de velocidad en espacio de estados.
- `PID_PJ1/`: datos medidos con un MPU6050, su gráfica y un modelo PID en Simulink.
- `pp/`: plantillas para obtener, analizar y controlar una planta.
- El resto son ejercicios de Laplace, Bode y espacio de estados.

Requiere MATLAB con Control System Toolbox, y Simulink para los `.slx`. En esta copia no se volvió a ejecutar nada en MATLAB.

**Créditos:** la identificación de la planta, `PID_PJ1/` y el controlador discreto de `discretizarPlanta.m` son de un proyecto en grupo de Jhojan Jiménez, Cristian Emmanuel Lara Chacón y Kristhel Romina Heredia Godoy.

## English summary

MATLAB coursework on DC motor speed and position control: state feedback, lead-lag compensation, discretisation and PID, with one measured step response (MPU6050) in `PID_PJ1/`.

**Credits:** the plant identification, `PID_PJ1/` and the discrete controller in `discretizarPlanta.m` come from a group project by Jhojan Jiménez, Cristian Emmanuel Lara Chacón and Kristhel Romina Heredia Godoy.
