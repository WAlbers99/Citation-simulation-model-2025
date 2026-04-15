clear all

input_file = "../results/failure_ndi_controller.mat";
data = load(input_file);
data = data.data;

failure_moment = find(data.get("failure_signal").Values.Data==1);
if ~isempty(failure_moment)
failure_moment = failure_moment(1);
end


%% get the parameters indices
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

% if the failure moment does not exist we can leave it empty 
% otherwise get the first moment where the failure is given to mark it


figure(1)
clf
hold on

% plot trajectory and direction
plot3(position.data(:,2),position.data(:,1),  altitude.data, 'b', 'LineWidth',1.5)

if ~isempty(failure_moment)
    plot3(position.data(failure_moment:end,2),position.data(failure_moment:end,1),  altitude.data(failure_moment:end,:), 'r', 'LineWidth',1.5)

end


quiver3( ...
    position.data(arrow_indices,2), ...
    position.data(arrow_indices,1), ...
    altitude.data(arrow_indices), ...
    dx(arrow_indices), ...
    dy(arrow_indices), ...
    dz(arrow_indices), ...
    0.2, 'k', 'LineWidth',1.5)

view(160,60)

% if ~isempty(failure_moment)
% legend({'', '',}, 'Location', 'east')
% end


grid minor
zlim([0 2000])
zlabel('altitude (m)')
xlabel('x (m)')
ylabel('y (m)')
hold off

%% statistical metric during flights

variance_data = data.get("spectral_innovation").Values;
labels_statistical = ['Cx' 'Cz' "Cm" 'Cy' 'Cl' 'Cn'];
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
    '-.', 'Actuator failure', ...
    'Color', [1 0 0 0.01], ...
    'LineWidth', 0.05)
end
ylim([-0.5e-5 4e-4])
xlim([0 variance_data.Time(end)])
grid on 
grid minor
ylabel('Monitoring metric (-)')
legend(labels_statistical,'Location','NorthEast')
xlabel("t (s)")
hold off

%% parameter convergence

param = data.get("parameters").Values;

names.x = {'Cx0', 'Cxa', 'Cxa2',  'Cxq', 'Cxde'};
names.z = {'Cz0', 'Cza', 'Czq', 'Czde'};
names.m = {'Cm0', 'Cma', 'Cmq', 'Cmde'};
names.y = {'Cy0', 'Cyb', 'Cyp','Cyr', 'Cyda', 'Cydr'};
names.l = {'Cl0', 'Clb', 'Clp','Clr', 'Clda', 'Cldr'};
names.n = {'Cn0', 'Cnb', 'Cnp','Cnr', 'Cnda', 'Cndr'};

p.x = param.Data(:,param_idx.cx(1,[1,2,4,5,]));
p.y = param.Data(:,param_idx.cy);
p.z = param.Data(:,param_idx.cz);
p.l = param.Data(:,param_idx.cl);
p.m = param.Data(:,param_idx.cm);
p.n = param.Data(:,param_idx.cn);

function parameter_plot(parameters,names,time, failure_moment, fignum)
figure(fignum)
clf
hold on
plot(time,parameters)
if ~isempty(failure_moment)
xline(time(failure_moment), ...
    '-.', 'Actuator failure', ...
    'Color', [1 0 0 0.01], ...
    'LineWidth', 0.05)
end
legend(names)
grid minor
xlim([0 time(end)])

xlabel('t (s)')
ylabel('coefficient') 
hold off

end

parameter_plot(p.x, names.x([1,2,4,5]), param.Time, failure_moment,4)
parameter_plot(p.y, names.y, param.Time, failure_moment,5)
parameter_plot(p.z, names.z, param.Time, failure_moment,6)
parameter_plot(p.l, names.l, param.Time, failure_moment,7)
parameter_plot(p.m, names.m, param.Time, failure_moment,8)
parameter_plot(p.n, names.n, param.Time, failure_moment,9)



%% reference tracking, actuator command and actuator state

