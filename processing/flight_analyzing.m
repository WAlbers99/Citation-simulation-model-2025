clear all

flight_type = 'failure'; %baseline, failure
controller = 'indi'; %rate, ndi, indi
storage_path = flight_type + "_"+ controller;
file_path = "..\results\" + storage_path + ".mat";
% file_path = "..\results\" + "test_flight_forgetting.mat";
% file_path = "..\results\monitoring_baseline_adaptive_forgetting_factor_10.mat";
data = load(file_path);
data = data.data;

failure_moment = find(data.get("failure_signal").Values.Data==1);
if ~isempty(failure_moment)
failure_moment = failure_moment(1);
end


% get the parameters indices
% --- sizes per channel (number of parameters) ---
param_idx = struct();
param_idx.n_cx = 5;
param_idx.n_cy = 6;
param_idx.n_cz = 4;

param_idx.n_cl = 6;
param_idx.n_cm = 4;
param_idx.n_cn = 6;


% --- parameter indexing (stacked theta vector) ---
k = 1;

param_idx.cx = k:(k + param_idx.n_cx - 1);  k = k + param_idx.n_cx;
param_idx.cy = k:(k + param_idx.n_cy - 1);  k = k + param_idx.n_cy;
param_idx.cz = k:(k + param_idx.n_cz - 1);  k = k + param_idx.n_cz;
param_idx.cl = k:(k + param_idx.n_cl - 1);  k = k + param_idx.n_cl;
param_idx.cm = k:(k + param_idx.n_cm - 1);  k = k + param_idx.n_cm;
param_idx.cn = k:(k + param_idx.n_cn - 1);

param_idx.total_length = param_idx.cn(end);

% flattened covariance lengths per channel (n^2)
cov_idx.n_cx = param_idx.n_cx * param_idx.n_cx;
cov_idx.n_cy = param_idx.n_cy * param_idx.n_cy;
cov_idx.n_cz = param_idx.n_cz * param_idx.n_cz;
cov_idx.n_cl = param_idx.n_cl * param_idx.n_cl;
cov_idx.n_cm = param_idx.n_cm * param_idx.n_cm;
cov_idx.n_cn = param_idx.n_cn * param_idx.n_cn;

% store covariance indices for the memory blocks (flattened P vector)
k = 1;

cov_idx.cx = k:(k + cov_idx.n_cx - 1);  k = k + cov_idx.n_cx;
cov_idx.cy = k:(k + cov_idx.n_cy - 1);  k = k + cov_idx.n_cy;
cov_idx.cz = k:(k + cov_idx.n_cz - 1);  k = k + cov_idx.n_cz;
cov_idx.cl = k:(k + cov_idx.n_cl - 1);  k = k + cov_idx.n_cl;
cov_idx.cm = k:(k + cov_idx.n_cm - 1);  k = k + cov_idx.n_cm;
cov_idx.cn = k:(k + cov_idx.n_cn - 1); 
cov_idx.total_length = cov_idx.cn(end);


threshold.x = 9e-5;
threshold.z = 1e-4;
threshold.m = 1e-4;
threshold.y = 1.3e-5;
threshold.l = 1e-6;
threshold.n = 2e-7; 



%% trajectory plot

% load position data
position = data.get("Position").Values;
altitude = data.get("altitude").Values;

% make preparations for the direction arrows
step_for_arrows = 50 * 100;
arrow_indices =1:step_for_arrows:length(position.data(:,2));
dy = diff(position.data(:,1));
dx = diff(position.data(:,2));
dz = diff(altitude.data);

% plot trajectory and direction

figure(1)
clf
hold on
% trajectory
plot3(position.data(:,2),position.data(:,1),  altitude.data, 'b', 'LineWidth',1.5)

if ~isempty(failure_moment)
    plot3(position.data(failure_moment:end,2),position.data(failure_moment:end,1),  altitude.data(failure_moment:end,:), 'r', 'LineWidth',1.5)

end

% direction arrows
quiver3( ...
    position.data(arrow_indices,2), ...
    position.data(arrow_indices,1), ...
    altitude.data(arrow_indices), ...
    dx(arrow_indices), ...
    dy(arrow_indices), ...
    dz(arrow_indices), ...
    0.5, 'k', 'LineWidth',2)

view(160,60)


grid minor
zlim([0 8000])
zlabel('altitude (m)')
xlabel('x (m)')
ylabel('y (m)')
exportgraphics(gcf, storage_path + '\flight_trajectory.pdf');
hold off

%% statistical metric during flights

variance_data = data.get("spectral_innovation").Values;
labels_statistical = ['C_x' 'C_z' "C_m" 'C_y' 'C_l' 'C_n'];
colors = lines(20);
% colors = colors(1:2:20,:);

figure(2)
clf
hold on
for i = 1:6
    plot(variance_data.Time, variance_data.Data(:,i),'color',colors(i+1,:), "LineWidth", 1.5)
end

if ~isempty(failure_moment)
xline(variance_data.Time(failure_moment), ...
    '-.', ...
    'Color', [1 0 0 0.01], ...
    'LineWidth', 0.05)
    legend([labels_statistical, 'failure'],'Location','NorthEast')
else
    legend(labels_statistical,'Location','NorthEast')
end
ylim([-0.5e-5 4e-4])
xlim([0 variance_data.Time(end)])
grid on 
grid minor
ylabel('Monitoring metric (-)')
xlabel("t (s)")
hold off

%% parameter convergence

param = data.get("parameters").Values;

names.x = {'C_{x0}', 'C_{xa}', 'C_{xa2}','C_{xq}', 'C_{xde}'};
names.z = {'C_{z0}', 'C_{za}', 'C_{zq}', 'C_{zde}'};
names.m = {'C_{m0}', 'C_{ma}', 'C_{mq}', 'C_{mde}'};
names.y = {'C_{y0}', 'C_{yb}', 'C_{yp}', 'C_{yr}', 'C_{yda}', 'C_{ydr}'};
names.l = {'C_{l0}', 'C_{lb}', 'C_{lp}', 'C_{lr}', 'C_{lda}', 'C_{ldr}'};
names.n = {'C_{n0}', 'C_{nb}', 'C_{np}',' C_{nr}', 'C_{nda}', 'C_{ndr}'};

p.x = param.Data(:,param_idx.cx(1,[1,2,4,5,]));
p.y = param.Data(:,param_idx.cy);
p.z = param.Data(:,param_idx.cz);
p.l = param.Data(:,param_idx.cl);
p.m = param.Data(:,param_idx.cm);
p.n = param.Data(:,param_idx.cn);

function parameter_plot(parameters,names,time, failure_moment, fignum, storage_info, storage_path, titlename)
figure(fignum)
clf
set(gcf, 'Position', [100, 100, 600, 200]);    

hold on


plot(time,parameters, 'LineWidth',1.5)
if ~isempty(failure_moment)
xline(time(failure_moment), ...
    '-.',  ...
    'Color', [1 0 0 0.01], ...
    'LineWidth', 0.05)
    legend([names, 'failure'])
else
    legend(names)
end
grid minor
xlim([0 time(end)])
title(titlename)

xlabel('t (s)')
ylabel('coefficient') 
hold off
if storage_info
    coefficient = names{1}(4);
    exportgraphics(gcf, storage_path + '\'+ coefficient + '_coefficients.pdf');
    if ~isempty(failure_moment)
    xlim([failure_moment*0.01-0.1, failure_moment*0.01+4])
    
    if coefficient == 'y'
    ylim([-0.1 0.3])
    end
    exportgraphics(gcf, storage_path + '\'+ coefficient + '_coefficients_zoomed.pdf');

    end
end

end

time = 0:0.01:size(param.Time);
save_flag = true;
parameter_plot(p.x, names.x([1,2,4,5]), variance_data.Time, failure_moment,4,save_flag, storage_path, ['X force coefficients ('  flight_type  ')'])
parameter_plot(p.y, names.y,            variance_data.Time, failure_moment,5,save_flag, storage_path, ['Y force coefficients ('  flight_type  ')'])
parameter_plot(p.z, names.z,            variance_data.Time, failure_moment,6,save_flag, storage_path, ['Z force coefficients ('  flight_type  ')'])
parameter_plot(p.l, names.l,            variance_data.Time, failure_moment,7,save_flag, storage_path, ['Roll moment coefficients ('  flight_type  ')'])
parameter_plot(p.m, names.m,            variance_data.Time, failure_moment,8,save_flag, storage_path, ['Pitch moment coefficients ('  flight_type  ')'])
parameter_plot(p.n, names.n,            variance_data.Time, failure_moment,9,save_flag, storage_path, ['Yaw moment coefficients ('  flight_type  ')'])



%% reference tracking, actuator command and actuator state

save_flag = true;

actuator_commands = data.get('Actuator commands').Values;
actuator_state =    data.get("Actuators actual").Values;
pilot_commands = data.get('Pilot_inputs').Values;
pqr = data.get("pqr").Values;
beta = data.get('alpha_beta').Values;

figure(10)
clf
set(gcf, 'Position', [100, 100, 600, 200]);    
hold on
plot(actuator_state.Time, actuator_commands.data(:,1)*180/pi )
plot(actuator_state.Time, actuator_state.data(:,1)*180/pi, '--' )
grid minor
xlim([0 actuator_state.Time(end)])
xlabel('t (s)')
ylabel('\delta_e (deg)')
title('Elevator')
if ~isempty(failure_moment)
    xline(pilot_commands.Time(failure_moment), ...
    '-.',  ...
    'Color', [1 0 0 0.01], ...
    'LineWidth', 0.05)
    legend( 'command', 'state', 'failure', 'Location','SouthEast')

else
    legend( 'command', 'state', 'Location','SouthEast')

end

if save_flag
    exportgraphics(gcf, storage_path + '\elevator.pdf');
end

hold off

figure(11)
clf
set(gcf, 'Position', [100, 100, 600, 200]);    
hold on
plot(actuator_state.Time, actuator_commands.data(:,2)*180/pi )
plot(actuator_state.Time, actuator_state.data(:,2)*180/pi, '--')
grid minor
xlim([0 actuator_state.Time(end)])
max_deflection = max(abs(actuator_commands.data(:,2)*180/pi));
% ylim([-max_deflection,max_deflection])

xlabel('t (s)')
ylabel('\delta_a (deg)')
title('Aileron')
if ~isempty(failure_moment)
    xline(pilot_commands.Time(failure_moment), ...
    '-.',  ...
    'Color', [1 0 0 0.01], ...
    'LineWidth', 0.05)
    legend( 'command', 'state', 'failure', 'Location','southeast')

else
    legend( 'command', 'state', 'Location','NorthEast')

end
if save_flag
    exportgraphics(gcf, storage_path + '\aileron.pdf');
    if ~isempty(failure_moment)
         xlim([failure_moment*0.01-0.1, failure_moment*0.01+10])
         exportgraphics(gcf, storage_path + '\aileron_zoomed.pdf');
    end
end

hold off

figure(12)
clf
set(gcf, 'Position', [100, 100, 600, 200]);    
hold on
plot(actuator_state.Time, actuator_commands.data(:,3)*180/pi )
plot(actuator_state.Time, actuator_state.data(:,3)*180/pi, '--')
grid minor
xlabel('t (s)')
xlim([0 actuator_state.Time(end)])
ylim([-5,5])
ylabel('\delta_r (deg)')
title('rudder')

if ~isempty(failure_moment)
    xline(pilot_commands.Time(failure_moment), ...
    '-.',  ...
    'Color', [1 0 0 0.01], ...
    'LineWidth', 0.05)
    legend( 'command', 'state', 'failure', 'Location','SouthEast')

else
    legend( 'command', 'state', 'Location','SouthEast')

end

if save_flag
    exportgraphics(gcf, storage_path + '\rudder.pdf');
end

hold off

figure(13)
clf
set(gcf, 'Position', [100, 100, 600, 200]);    
hold on
plot(pilot_commands.Time, -0.5*pilot_commands.data(:,1)*180/pi); %scale by -0.5 at command filtering
plot(pqr.Time, pqr.data(:,2)*180/pi);
grid minor
xlim([0 pilot_commands.Time(end)])
% ylim([-6, 6])
xlabel('t (s)')
ylabel('Pitch rate (deg/s)');
if ~isempty(failure_moment)
    xline(pilot_commands.Time(failure_moment), ...
    '-.',  ...
    'Color', [1 0 0 0.01], ...
    'LineWidth', 0.05)
    legend( 'q_{ref}', 'q', 'failure', 'Location','SouthEast')

else
    legend( 'q_{ref}', 'q', 'Location','SouthEast')

end
if save_flag
    exportgraphics(gcf, storage_path + '\pitchrate.pdf');
end

hold off

figure(14)
clf
set(gcf, 'Position', [100, 100, 600, 200]);    
hold on
plot(pilot_commands.Time, -0.5*pilot_commands.data(:,2)*180/pi); %scale by -0.5 at command filtering
plot(pqr.Time, pqr.data(:,1)*180/pi);
xlim([0 pilot_commands.Time(end)])
% ylim([-20, 20])
grid minor
xlabel('t (s)')
ylabel('Roll rate (deg/s)');
legend('p_{ref}', 'p')
if ~isempty(failure_moment)
    xline(pilot_commands.Time(failure_moment), ...
    '-.',  ...
    'Color', [1 0 0 0.01], ...
    'LineWidth', 0.05)
    legend( 'p_{ref}', 'p', 'failure', 'Location','NorthEast')

else
    legend( 'p_{ref}', 'p', 'Location','NorthEast')

end

if save_flag
    exportgraphics(gcf, storage_path + '\rollrate.pdf');
     if ~isempty(failure_moment)
        xlim([failure_moment*0.01-0.1, failure_moment*0.01+10])
        exportgraphics(gcf, storage_path + '\rollrate_zoomed.pdf');
    end
end

hold off

figure(15)
clf
set(gcf, 'Position', [100, 100, 600, 200]);    
hold on
plot(pilot_commands.Time, 0.5*pilot_commands.data(:,3)*180/pi); %scale by 0.5 at command filtering
plot(beta.Time, beta.data(:,2)*180/pi);
grid minor
xlim([0 pilot_commands.Time(end)])
if ~isempty(failure_moment)
    xline(pilot_commands.Time(failure_moment), ...
    '-.',  ...
    'Color', [1 0 0 0.01], ...
    'LineWidth', 0.05)
    legend( '\beta_{ref}', '\beta', 'failure', 'Location','SouthEast')

else
    legend( '\beta_{ref}', '\beta', 'Location','SouthEast')

end

xlabel('t (s)')
ylabel('\beta (deg)' );
ylim([-5,5])
if save_flag
    exportgraphics(gcf, storage_path + '\sideslip.pdf');
end

hold off
%%
% phi = data.get("attitude").Values;
% plot(phi.Time,phi.Data(:,1)*180/pi)

%% Statistical metrics traces

labels = ["C_x", "C_m", "C_z", "C_y", "C_l", "C_n"];
save_flag = true;

metrics = data.get("spectral_innovation").Values;

thresholds = [threshold.x, threshold.m, threshold.z, threshold.y, threshold.l, threshold.n];

for i=1:6
    figure(15+i)
    clf
    % set(gcf, 'Position', [100, 100, 600, 200]);  
    set(gcf)
    hold on
    plot(metrics.Time, metrics.Data(:,i)); 
    grid minor
    xlim([0 metrics.Time(end)])

    % max_dev = max(metrics.Data(20 * 100:end,i));
    % ylim([0 max_dev])

    xlabel('t (s)')
    ylabel('\sigma^2' )
    title('Statistical metric for ' + labels(i))
    yline(thresholds(i),... 
          '--', ...
        'Color', 'm', ...
        'LineWidth', 0.05)

    lim = max(1.1*thresholds(i), max(metrics.Data(500:end,i)));
    ylim([0 lim])


    if ~isempty(failure_moment)
        xline(metrics.Time(failure_moment), ...
        '-.', ...
        'Color', 'r', ...
        'LineWidth', 0.05)
        legend('Metric', 'threshold', 'failure')
    else
        legend('Metric', 'threshold')
    end

    hold off 


    if save_flag
        exportgraphics(gcf, storage_path+ '\'  + labels(i) + '_statistical_metric.pdf');
        if ~isempty(failure_moment)
            xlim([failure_moment*0.01-0.1, failure_moment*0.01+4])
        exportgraphics(gcf, storage_path+ '\'  + labels(i) + '_statistical_metric_zoomed.pdf');
        end
     end
end

%% covariance plots
save_flag = true;
cov = data.get("cov_params").Values;
labels = ["C_x", "C_y", "C_z", "C_l", "C_m", "C_n"];
for i=1:6

    figure(22+i)
    clf
    set(gcf, 'Position', [100, 100, 600, 150]);    

    if i==1
        indices = cov_idx.cx;
        % this includes the aoa^2 term (3rd term) which is removed
        indices = reshape(indices, [param_idx.n_cx,param_idx.n_cx] );
        indices = indices([1 2 4 5],[ 1 2 4 5]);
        indices = indices(:);
    elseif i==2 
        indices = cov_idx.cy;
    elseif i==3 
        indices = cov_idx.cz;
    elseif i==4
        indices = cov_idx.cl;
    elseif i==5  
        indices = cov_idx.cm;
    else
        indices = cov_idx.cn;
    end

    max_value = max(cov.Data(indices,:));
    hold on
    plot(cov.Time, max_value,'Color', 'b', 'linewidth', 1.5)
    plot(cov.Time, abs(cov.Data(indices,:)), 'Color', [0.5 0.5 0.5], 'linewidth', 0.5)
    title(string(labels(i)) + " covariance")
    grid minor
    xlim([0 metrics.Time(end)])
    xlabel('t (s)')
    ylabel('|\sigma_{ij}|^2')
    hold off
    if save_flag
        exportgraphics(gcf, storage_path+ '\'  + labels(i) + '_covariance.pdf');
    end

end



