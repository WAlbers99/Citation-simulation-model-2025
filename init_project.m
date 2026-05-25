%% runtime parameters

INVERSION_CONTROLLER = Simulink.Parameter(0); %NDI= 0, INDI =1;
runtime_param = struct();
runtime_param.monitoring_method = 3; % 0 dynamic, 1 acf,2 mov square, 3 variance

runtime_param.const_lambda = 1;
runtime_param.sigma0 = 3;
runtime_param.min_lambda = 0.25;

n_window = 25;

% monitoring parameters
acf_params = struct();
acf_params.treshold = 3e-4;
acf_params.k_gap = 6;
acf_params.N_window = n_window;

mov_square_avg = struct();
mov_square_avg.n_samples = n_window;
mov_square_avg.treshold = 3e-4;

spectral_analysis_param = struct();
spectral_analysis_param.threshold = 2e-4; 
spectral_analysis_param.N_window = n_window; 

threshold.x = 9e-5;
threshold.z = 1e-4;
threshold.m = 1e-4;
threshold.y = 1.3e-5;
threshold.l = 1e-6;
threshold.n = 2e-7; 

% gains and time constants

classical_gains = struct();
classical_gains.aileron.p = -1;
classical_gains.aileron.i = -0.5;
classical_gains.elevator.p = -2;
classical_gains.elevator.i = -1.5;
classical_gains.rudder.p = -2;
classical_gains.rudder.i = -0.1;

ndi_lc = struct();
ndi_lc.pitch.p   =  10;
ndi_lc.roll.p    =  10;
ndi_lc.yaw.p     =  10;
ndi_lc.pitch.i   =  5;
ndi_lc.roll.i    =  5;
ndi_lc.yaw.i     =  1;


indi_lc = struct();
indi_lc.pitch.p   = 10;
indi_lc.pitch.i   = 5;
indi_lc.roll.p    = 10;
indi_lc.roll.i    = 5;
indi_lc.yaw.p     = 10;
indi_lc.yaw.i     = 1;

joystick_filtering.pitch = 0.3;
joystick_filtering.roll  = 0.3;
joystick_filtering.beta  = 0.3;

sideslip_controller = struct();
sideslip_controller.p = -2;
sideslip_controller.i = -1;

%% constant parameters

Inertia.Ixx = 11187.8; %kg m^2
Inertia.Iyy = 22854.8; %kg m^2
Inertia.Izz = 31974.8; %kg m^2
Inertia.Ixz = 1930.1;  %kg m^2

Inertia.I = [Inertia.Ixx,   0,              -Inertia.Ixz;
              0,            Inertia.Iyy,    0;
             -Inertia.Ixz,   0,             Inertia.Izz];  %kg m^2

Inertia.Iinv = inv(Inertia.I);

aircraft.b = 13.250; %m
aircraft.S = 24.99; % m^2
aircraft.c =  1.9910; %m
aircraft.m = 4500; % kg

atmos.g = 9.80665; %m^2
atmos.lamda_trop = -0.0065; % k/m
atmos.T0 = 288.15; %k
atmos.rho0 = 1.225;%kg/m3
atmos.h_trop = 11000; % m
atmos.h_strato = 20000; %m
atmos.h0 = 0;%
atmos.R = 287.05; %m^2/s^2 K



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


% --- initial parameters and covariance

%have a small value here otherwise, get the singular matrix warnings at the
%beginning of the simulation
base_params = 0.01*ones(31,1); 
cov = struct();
large_value = 10000;
cov.cx = large_value*eye(param_idx.n_cx);
cov.cy = large_value*eye(param_idx.n_cy);
cov.cz = large_value*eye(param_idx.n_cz);
cov.cl = large_value*eye(param_idx.n_cl);
cov.cm = large_value*eye(param_idx.n_cm);
cov.cn = large_value*eye(param_idx.n_cn);

% indi parameters are fixed
% params_indi = load("results/baseline_ndi_controller.mat");
% params_indi = params_indi.data.Data.get('Parameters');
% params_indi= params_indi(end,:);
% Keep all params and select filtered at simulink initialization
params_indi = [ ...
   -0.0392,    0.6211,0, -14.1503,   -0.770,  ... %cx
    0.0000,   -0.7523,   -0.0591,    0.852,  -0.0354,    0.2300, ... %Cy
   -0.1551,   -5.4704,   -7.1932,   -0.678,  ... %Cz
    0.0000,   -0.1035,   -0.4516,    0.177,  -0.1828,    0.0321,  ... %Cl
    0.0102,   -0.6581,   -3.1212,   -0.967,... %Cm
   -0.0000,    0.1481 ,  -0.0800 ,  -0.2091, -0.0079,   -0.0952,  ... %Cn
];


% assign structs to the model workspace
mdl = 'Citation_FlightGear_v2';
mw  = get_param(mdl,'ModelWorkspace');

% assign the structs to the model workspace
assignin(mw,'Inertia',Inertia);
assignin(mw,'aircraft',aircraft);
assignin(mw,'atmos',atmos);

assignin(mw,'param_idx',param_idx);
assignin(mw,'cov_idx',cov_idx);


% Create Bus object for param_idx in BASE 
busInfo = Simulink.Bus.createObject(param_idx);         
ParamIdxBus = evalin('base', busInfo.busName);
assignin('base','ParamIdxBus', ParamIdxBus);
evalin('base', ['clear ' busInfo.busName]);              

% Create Bus object for cov_idx in BASE
busInfo = Simulink.Bus.createObject(cov_idx);
CovIdxBus = evalin('base', busInfo.busName);
assignin('base','CovIdxBus', CovIdxBus);
evalin('base', ['clear ' busInfo.busName]);

assignin(mw, "acf_params", acf_params)
assignin(mw, "mov_square_avg", mov_square_avg)
assignin(mw, "spectral_analysis_param", spectral_analysis_param)


