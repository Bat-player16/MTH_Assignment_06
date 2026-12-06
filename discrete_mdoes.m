% runs discrete modal analysis 
% solves a generalized eigenvalue problem using 'eig'

clear;
clc;
clf;
close all;

%% params
total_mass = 100;
tension_force = 5;
string_length = .05;
damping_coeff = .0002;

p_roe = total_mass/string_length;
c_wave=sqrt(tension_force/p_roe);

% comparing low and high masses
mass_counts = [5;200;400];
mode_number = 1;

%% calculate mode shapes and natural frequencies

U_mode_shapes_list = cell(length(mass_counts), 1);
natural_freqs_list = cell(length(mass_counts), 1);
x_discrete_list = cell(length(mass_counts), 1);

for i = 1:length(mass_counts) % go through each mass for mode shapes/freqs
    num_masses = mass_counts(i);
    dx = string_length / (num_masses + 1);
    mass_per_segment = p_roe * dx;
    spring_stiffness = tension_force / dx;
    M_matrix = mass_per_segment * eye(num_masses);
    K_matrix = spring_stiffness * (diag(2*ones(num_masses, 1)) + diag(-ones(num_masses - 1, 1), 1) + diag(-ones(num_masses - 1, 1), -1));

    [U_mode_shapes, eig_vals_matrix] = eig(K_matrix, M_matrix);
    eig_vals = diag(eig_vals_matrix);

    %% sort in ascending order
    [eig_vals, sort_indices] = sort(eig_vals);
    U_mode_shapes = U_mode_shapes(:, sort_indices);

    natural_freqs = sqrt(eig_vals);
    x_discrete = (1:num_masses)'*dx;

    U_mode_shapes_list{i} = U_mode_shapes;
    natural_freqs_list{i} = natural_freqs;
    x_discrete_list{i} = x_discrete;
end

% %% plot mode shapes
% figure('Position',[100 100 1000 500]);
% hold on;
% 
% for i = 1:length(mass_counts)
%     num_masses = mass_counts(i);
%     U_mode_shapes = U_mode_shapes_list{i};
%     x_discrete = x_discrete_list{i};
%     U_mode = U_mode_shapes(:, mode_number);
%     U_mode = U_mode / max(abs(U_mode));
%     plot(x_discrete, U_mode, 'o-', 'LineWidth', 2, 'DisplayName', sprintf('N = %d', num_masses));
% end
% 
% xlabel('Position (m)', 'Interpreter', 'latex');
% ylabel('Mode shape amplitude', 'Interpreter', 'latex');
% title(sprintf('Discrete Mode Shape %d', mode_number), 'Interpreter', 'latex');
% legend();
% grid on;
% set(gca, 'FontSize', 16, 'TickLabelInterpreter', 'latex');
% 
% for i = 1:length(mass_counts)
%     natural_freqs = natural_freqs_list{i};
%     fprintf('N = %d, Mode %d frequency = %.6f rad/s\n', mass_counts(i), mode_number, natural_freqs(mode_number));
% end
