% runs continuous modal analysis
clc;
clear;
clf;

%% run discrete_mdoes first
run('discrete_mdoes.m');
freq_discrete = natural_freqs_list;
mode_shapes_discrete = U_mode_shapes_list;
xlist_discrete = x_discrete_list;

%% compute mode shapes and resonant freqs for a continuous system
total_mass = 100;
tension_force = 5;
string_length = .05;
damping_coeff = .0002;
dx = string_length/(num_masses+1);
w_in = 0.1;
h_in = 0.1;

p_roe = total_mass/string_length;
c_wave=sqrt(tension_force/p_roe);


%list of x points (including the two endpoints)
xlist_continuous = linspace(0,string_length,num_masses+2);
mode_numbers = 1:6; % first 6 mode shapes

% getting eigenvectors and eigvalues
mode_shapes_cont = zeros(length(mode_numbers), length(xlist_continuous));
freq_cont = zeros(size(mode_numbers));
for mode_index = 1:length(mode_numbers)
    mode_number = mode_numbers(mode_index);
    mode_shapes_cont(mode_index, :) = sin(mode_number*pi*xlist_continuous/string_length);
    freq_cont(mode_index) = c_wave * mode_number * pi / string_length;
end

disp(table(mode_numbers', freq_cont', 'VariableNames', {'Mode Number', 'Angular Freq (rads/s)'}))

%% plot comparison discrete to continuous

mode_number = 1;
mass_counts = [5;400]; %[5;200;400];
figure();
hold on;

% cont mode shape
plot(xlist_continuous, mode_shapes_cont(mode_number,:), 'o-', 'LineWidth', 3, 'Color', 'green', 'DisplayName', 'Continuous');

for i = 1:length(mass_counts)
    U_mode = mode_shapes_discrete{i}(:,mode_number);
    x_discrete = xlist_discrete{i};
    x_discrete_plot = [0; x_discrete; string_length];
    U_mode_plot = [0; U_mode; 0];
    U_mode_plot = U_mode_plot/max(abs(U_mode_plot));
    plot(x_discrete_plot, U_mode_plot, 'o--', 'LineWidth', 1, 'DisplayName', sprintf('Discrete N = %d', mass_counts(i)))
end
xlabel('Position (m)', 'Interpreter', 'latex');
ylabel('Mode shape amplitude', 'Interpreter', 'latex');
title(sprintf('Mode %d: Continuous vs. Discrete', mode_number), 'Interpreter', 'latex');
legend();
grid on;
set(gca, 'FontSize', 16, 'TickLabelInterpreter', 'latex');


%% cont. plot semilog-y error
freq_cont_mode = freq_cont(mode_number);
freq_discrete_mode = zeros(length(mass_counts), 1);
for i = 1:length(mass_counts)
    freq_discrete_mode(i) = freq_discrete{i}(mode_number);
end
freq_error = abs(freq_discrete_mode - freq_cont_mode) / freq_cont_mode;
figure();
semilogy(mass_counts, freq_error, 'o-', 'MarkerFaceColor', 'b', 'MarkerSize', 8);
xlabel('Number of Masses', 'Interpreter', 'latex');
ylabel('Approximate Discrete approx. Error', 'Interpreter', 'latex');
title(sprintf('Mode %d: Discrete Frequency Error', mode_number), 'Interpreter', 'latex');
grid on;
legend();
set(gca, 'FontSize', 16, 'TickLabelInterpreter', 'latex');


%% harmonic plot
figure();
hold on;
plot(mode_numbers, freq_cont, 'ko', 'MarkerFaceColor', 'k', 'DisplayName', 'Continuous');
for i = 1:length(mass_counts)
    modes = min(length(mode_numbers), length(freq_discrete{i}));
    plot(mode_numbers(1:modes), freq_discrete{i}(1:modes), 'o-', 'DisplayName', sprintf('Discrete N = %d', mass_counts(i)));

end

xlabel('Harmonic Index (mode number)', 'Interpreter', 'latex');
ylabel('Angular Resonant Frequency (rads/s)', 'Interpreter', 'latex');
title(sprintf('Discrete vs. Continuous Resonant Frequencies'), 'Interpreter', 'latex');
grid on;
legend('location', 'northwest');
set(gca, 'FontSize', 16, 'TickLabelInterpreter', 'latex');


%% harmonic plot: N = mass_counts(1)
figure();
hold on;

plot(mode_numbers, freq_cont, 'ko', 'MarkerFaceColor', 'k', 'DisplayName', 'Continuous');

modes = min(length(mode_numbers), length(freq_discrete{1}));
plot(mode_numbers(1:modes), freq_discrete{1}(1:modes), 'o-', 'DisplayName', sprintf('Discrete N = %d', mass_counts(1)));

xlabel('Harmonic Index (mode number)', 'Interpreter', 'latex');
ylabel('Angular Resonant Frequency (rads/s)', 'Interpreter', 'latex');
title(sprintf('Discrete vs. Continuous Resonant Frequencies (N = %d)', mass_counts(1)), 'Interpreter', 'latex');
grid on;
legend('Location', 'northwest');
set(gca, 'FontSize', 16, 'TickLabelInterpreter', 'latex');
hold off;


%% harmonic plot: N = mass_counts(2)
figure();
hold on;

plot(mode_numbers, freq_cont, 'ko', 'MarkerFaceColor', 'k', 'DisplayName', 'Continuous');

modes = min(length(mode_numbers), length(freq_discrete{2}));
plot(mode_numbers(1:modes), freq_discrete{2}(1:modes), 'o-', 'DisplayName', sprintf('Discrete N = %d', mass_counts(2)));

xlabel('Harmonic Index (mode number)', 'Interpreter', 'latex');
ylabel('Angular Resonant Frequency (rads/s)', 'Interpreter', 'latex');
title(sprintf('Discrete vs. Continuous Resonant Frequencies (N = %d)', mass_counts(2)), 'Interpreter', 'latex');
grid on;
legend('Location', 'northwest');
set(gca, 'FontSize', 16, 'TickLabelInterpreter', 'latex');
hold off;
