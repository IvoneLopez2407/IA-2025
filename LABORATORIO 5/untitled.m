CARPETA_ORIGEN = 'imagenes1200'; % Ejemplo: 'C:\Ruta\A\Tu\Carpeta\De\Imagenes\Originales'

% Define el nombre de la nueva carpeta de destino
CARPETA_DESTINO = fullfile(fileparts(CARPETA_ORIGEN), 'Nuevas_Imagenes_Procesadas');

% Define la extensión de tus archivos
extension_pattern = '*.jpg'; % Puedes cambiar a '*.png', '*.jpeg', etc.

% Crea el patrón de expresión regular (RegEx) para extraer los valores.
% Captura la longitud (Grupo 1) y la altura (Grupo 3).
patron_regex = 'lon\(([\d.]+)([a-zA-Z]+)\)_alt\(([\d.]+)([a-zA-Z]+)\)';

% Nuevas dimensiones y tipo de imagen
TAMANO_FINAL = [70, 70]; % Ancho x Alto
% Nota: Las imágenes resultantes serán siempre PNG para asegurar consistencia
% y soporte de escala de grises.
EXTENSION_SALIDA = '.png'; 

%% 2. Preparar la Carpeta de Destino
if ~isfolder(CARPETA_DESTINO)
    mkdir(CARPETA_DESTINO);
    disp(['Carpeta de destino creada: ', CARPETA_DESTINO]);
else
    disp(['Carpeta de destino existente: ', CARPETA_DESTINO]);
end
disp('---');

%% 3. Recorrer la Carpeta y Procesar Archivos
archivos = dir(fullfile(CARPETA_ORIGEN, extension_pattern));
num_archivos = length(archivos);

if num_archivos == 0
    disp('No se encontraron archivos de imagen en la carpeta especificada.');
    return;
end

disp(['Iniciando procesamiento de ', num2str(num_archivos), ' archivos...']);

for i = 1:num_archivos
    nombre_archivo_original = archivos(i).name;
    ruta_original = fullfile(CARPETA_ORIGEN, nombre_archivo_original);
    
    % Aplicar la expresión regular para extraer los valores
    tokens = regexp(nombre_archivo_original, patron_regex, 'tokens', 'once');
    
    if ~isempty(tokens)
        % Extraer longitud y altura como strings y convertir a numérico
        lon_str = tokens{1}; 
        alt_str = tokens{3}; 
        longitud = str2double(lon_str);
        altura = str2double(alt_str);
        
        % ⭐️ CALCULAR EL PRODUCTO (LA "CLASE")
        producto = longitud * altura;
        nombre_producto_str = sprintf('%.2f', producto); % Formato con 2 decimales
        
        % Crear el nuevo nombre del archivo: PRODUCTO.ext
        nuevo_nombre = [nombre_producto_str, EXTENSION_SALIDA]; % Usar la nueva extensión
        ruta_nueva = fullfile(CARPETA_DESTINO, nuevo_nombre);
        
        try
            % --- 💡 PROCESAMIENTO DE LA IMAGEN: ESCALA DE GRISES Y REDIMENSIONAMIENTO ---
            img_color = imread(ruta_original); % Leer la imagen original
            
            % 1. Convertir a escala de grises si es una imagen a color
            if size(img_color, 3) == 3 % Si tiene 3 canales (RGB)
                img_gris = rgb2gray(img_color);
            else % Si ya es escala de grises o binaria
                img_gris = img_color;
            end
            
            % 2. Redimensionar a 100x100
            img_redimensionada = imresize(img_gris, TAMANO_FINAL);
            
            % 3. Guardar la imagen procesada en la nueva carpeta
            imwrite(img_redimensionada, ruta_nueva);
            
            disp(['✅ Procesado, escalado, gris y renombrado: ', nombre_archivo_original, ...
                  ' -> ', nuevo_nombre, ' (', num2str(TAMANO_FINAL(1)), 'x', num2str(TAMANO_FINAL(2)), 'px, gris)']);
            
        catch e
            disp(['❌ ERROR al procesar imagen ', nombre_archivo_original, ': ', e.message]);
        end
        
    else
        % No se encontró el patrón en el nombre
        disp(['⚠️ IGNORADO: Patrón de clase (lon/alt) no encontrado en: ', nombre_archivo_original]);
    end
end

disp('---');
disp('✅ Proceso completado. Revisa la nueva carpeta de destino.');