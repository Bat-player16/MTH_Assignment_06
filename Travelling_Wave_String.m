clc;
clear;
clf;
num_masses = 400;
total_mass = 100;
tension_force = 5;
string_length = .05;
damping_coeff = .0002;
dx = string_length/(num_masses+1);
w_in = 0.1;
h_in = 0.1;

p_roe = total_mass/string_length;
c_wave=sqrt(tension_force/p_roe);


% KEY VARS
% U -> displacement of the masses, one row per mass
% Uf -> displacement of the actuator
% V -> displacement and velocity in the same column vector
%   2 columns per mass: one displacement and one velocity
%   all displacement together, then all velocity together, like u_m1, u_m2, du_m1, du_m2

%list of x points (including the two endpoints)
xlist = linspace(0,string_length,num_masses+2);

Uf_func = @(t_in) triangle_pulse(t_in,w_in,h_in);
dUfdt_func = @(t_in) triangle_pulse_derivative(t_in,w_in,h_in);

%generate the struct
string_params = struct();
string_params.n = num_masses;
string_params.M = total_mass;
string_params.Uf_func = Uf_func;
string_params.dUfdt_func = dUfdt_func;
string_params.Tf = tension_force;
string_params.L = string_length;
string_params.c = damping_coeff;
string_params.dx = dx;
string_params.w_in = w_in;
string_params.p_roe = p_roe;
string_params.c_wave = c_wave;
string_params.h_in=h_in;
string_params.w_in=h_in;




%load string_params into rate function
my_rate_func = @(t_in,V_in) string_rate_func02(t_in,V_in,string_params);

%initial conditions
xlist = linspace(0, string_length, num_masses+2)'; % needs to be vertical

U0 = zeros(num_masses, 1);
dUdt0 = zeros(num_masses, 1);
V0 = [U0;dUdt0];

tspan = [0, 10];
tlist = linspace(tspan(1), tspan(end), 1001);
%run intergration
[tlist, Vlist] = ode45(my_rate_func, tlist, V0);

% test plot to see the mass 1 displacement and velocity (not for
% submission)
figure(1);
plot(tlist,Vlist(:,1)) % plotting the displacements for mass 1
hold on;
plot(tlist, Vlist(:,num_masses+1)); %plotting the velocity for mass 1

hold off;


    % VIDEO STUFF %%
fname='Travelling_Wave_Vid.avi';
mypath1 = 'C:\Users\msmith2\';
mypath2 = 'Downloads';

input_fname = [mypath1, mypath2,fname];
writerObj = VideoWriter(fname,'Motion JPEG AVI');
open(writerObj);
  % %% Initialize Simulation (also setup for video)
  fig2 = figure(2);
  hold on;
  string_path = plot(nan, nan, 'LineWidth', 1.5, 'Color','k');
  mass_path = plot(nan, nan, 'o', MarkerFaceColor='r' );
  peak_path = plot(nan, nan, '--','LineWidth', 1.5, 'Color','b');


 set(fig2,'units','pixels','position',[0 0 1440 1080]);
  xlabel('X Position (-)', FontSize=28,Interpreter='latex')
  ylabel('Y Position (-)', FontSize=28,Interpreter='latex')
  title('Travelling Wave Simulation', FontSize=32,Interpreter='latex')

peak_position=string_length.*ones(size(tlist));

change=c_wave*(tlist(2)-tlist(1));

peak_position_vel=-change;
change_multiplier=1;
sign=-1;
for i=2:length(tlist)
    peak_position(i)=peak_position(i)+change*change_multiplier*sign;
    if peak_position(i)==0

        peak_position(i:end)=0;
        change_multiplier=1;
        sign=1;
        

    elseif peak_position(i)==string_length

          peak_position(i:end)=string_length;
          change_multiplier=1;
          sign=-1;
    else
        change_multiplier=change_multiplier+1;

    end
end

 ax=gca;
  ax.XAxis.FontSize = 14;

ax.YAxis.FontSize = 14;
for m = 1:length(tlist)
        set(string_path,'XData',xlist,'YData',[0 Vlist(m,1:num_masses) Uf_func(tlist(m))])
        set(mass_path,'XData',xlist,'YData',[0 Vlist(m,1:num_masses) Uf_func(tlist(m))])
        set(peak_path,'XData',[peak_position(m) peak_position(m)],'YData',[-1 1])
        ylim([-.15, .15])
xlim([0,.05])

        drawnow

        % VIDEO STUFF 2, ELECTRIC BOOGALOO
        current_frame = getframe(fig2);
        writeVideo(writerObj,current_frame);
        pause(.005)
end
%MORE VIDEO STUFF
close(writerObj)