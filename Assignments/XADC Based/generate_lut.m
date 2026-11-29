clear;
clc;

% Create ROM initialization file
mem_file = fopen('rom_initial_file.coe', 'wt');

% Number of ROM addresses
PARA_NUM = 65536;

% COE file header
fprintf(mem_file, 'memory_initialization_radix=16;\n');
fprintf(mem_file, 'memory_initialization_vector=\n');

for i = 0:PARA_NUM-1

    % Convert ADC code to temperature in Celsius
    temp = (i/65536)*503.975 - 273.15;

    % Handle temperatures outside the display range
    if temp < 0
        temp = 0;
    elseif temp >= 100
        temp = 99;
    end

    % Preserve two decimal places
    value = fix(temp * 100);

    % Separate the four decimal digits
    tens = floor(value/1000);
    ones = mod(floor(value/100), 10);
    tenths = mod(floor(value/10), 10);
    hundredths = mod(value, 10);

    % Write four digits as packed BCD
    fprintf(mem_file, '%d%d%d%d', ...
        tens, ones, tenths, hundredths);

    if i < PARA_NUM-1
        fprintf(mem_file, ',\n');
    else
        fprintf(mem_file, ';\n');
    end
end

fclose(mem_file);

disp('ROM initialization file generated successfully.');
