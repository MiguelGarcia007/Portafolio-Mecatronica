% Regulador difuso tipo Mamdani para el electroaccionamiento de un robot manipulador
% Entradas: error de posición y su derivada. Salida: señal de control u.
% 7 funciones de pertenencia triangulares por variable y 49 reglas.
% Autor: Miguel García Villavicencio — UUNiT (Ufa, Rusia), 2026

fis = mamfis('Name', 'fuzzy_controller');

fis = addInput(fis, [-17000 17000], 'Name', 'error');
fis = addInput(fis, [-4e6 4e6],   'Name', 'd_error');
fis = addOutput(fis, [-11000 11000], 'Name', 'u');

labels = {'NB', 'NM', 'NS', 'ZE', 'PS', 'PM', 'PB'};

% Funciones de pertenencia base del error, escaladas al nuevo rango
scale_e = 17000 / 30000;   % el rango original era ±30000
mf_e = { ...
    [-35000*scale_e, -22000*scale_e, -8000*scale_e], ... % NB
    [-28000*scale_e, -18000*scale_e, -6000*scale_e], ... % NM
    [-14000*scale_e, -7000*scale_e, 0], ...              % NS
    [-3000*scale_e, 0, 3000*scale_e], ...                % ZE
    [0, 7000*scale_e, 14000*scale_e], ...                % PS
    [6000*scale_e, 18000*scale_e, 28000*scale_e], ...    % PM
    [8000*scale_e, 22000*scale_e, 35000*scale_e] ...     % PB
};

for i = 1:7
    fis = addMF(fis, 'error', 'trimf', mf_e{i}, 'Name', labels{i});
end

% Escalado para la derivada del error
scale_de = 4e6 / 17000 * 0.9;
for i = 1:7
    pts = mf_e{i} * scale_de;
    fis = addMF(fis, 'd_error', 'trimf', pts, 'Name', labels{i});
end

% Escalado para la salida u
scale_u = 11000 / 17000 * 1.15;
for i = 1:7
    pts = mf_e{i} * scale_u;
    fis = addMF(fis, 'u', 'trimf', pts, 'Name', labels{i});
end

% Tabla de reglas: [error d_error u peso operador]
ruleList = [ ...
    1 1 1 1 1; 1 2 1 1 1; 1 3 1 1 1; 1 4 1 1 1; 1 5 2 1 1; 1 6 3 1 1; 1 7 4 1 1; ...
    2 1 1 1 1; 2 2 1 1 1; 2 3 1 1 1; 2 4 2 1 1; 2 5 3 1 1; 2 6 4 1 1; 2 7 5 1 1; ...
    3 1 1 1 1; 3 2 1 1 1; 3 3 2 1 1; 3 4 3 1 1; 3 5 4 1 1; 3 6 5 1 1; 3 7 6 1 1; ...
    4 1 1 1 1; 4 2 2 1 1; 4 3 3 1 1; 4 4 4 1 1; 4 5 5 1 1; 4 6 6 1 1; 4 7 7 1 1; ...
    5 1 2 1 1; 5 2 3 1 1; 5 3 4 1 1; 5 4 5 1 1; 5 5 6 1 1; 5 6 7 1 1; 5 7 7 1 1; ...
    6 1 3 1 1; 6 2 4 1 1; 6 3 5 1 1; 6 4 6 1 1; 6 5 7 1 1; 6 6 7 1 1; 6 7 7 1 1; ...
    7 1 4 1 1; 7 2 5 1 1; 7 3 6 1 1; 7 4 7 1 1; 7 5 7 1 1; 7 6 7 1 1; 7 7 7 1 1 ];

fis = addRule(fis, ruleList);

writeFIS(fis, 'fuzzy_controller.fis');
