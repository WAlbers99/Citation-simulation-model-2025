
% set specific settings such that the structure loading works
mdl = 'Citation_FlightGear_v2';  
if ~bdIsLoaded(mdl)
    load_system(mdl);
end
set_param(mdl,'UnderspecifiedInitializationDetection','Simplified');

Inertia.Ixx = 15351; %kg m^2
Inertia.Iyy = 22965; %kg m^2
Inertia.Izz = 36220; %kg m^2
Inertia.Ixz = 1908; %kg m^2

aircraft.b = 13.250; %m
aircraft.S = 24.99; % m^2
aircraft.c =  1.9910; %m
aircraft.m = 5000; % kg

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

init_param = zeros(cov_idx.total_length, 1);

large_value = 10000;
cov.cx = large_value*eye(param_idx.n_cx);
cov.cy = large_value*eye(param_idx.n_cy);
cov.cz = large_value*eye(param_idx.n_cz);
cov.cl = large_value*eye(param_idx.n_cl);
cov.cm = large_value*eye(param_idx.n_cm);
cov.cn = large_value*eye(param_idx.n_cn);



%% ---- Make param_idx / cov_idx usable as Bus-typed Constant values ----
% Assumes you have already created the structs: param_idx and cov_idx

% Always put the structs in BASE, because your Constant blocks' Value
% parameters resolve from a workspace, and bus-typed constants typically
% expect the value to resolve there too.
assignin('base','param_idx',param_idx);
assignin('base','cov_idx',cov_idx);

% Create Bus object for param_idx in BASE (do NOT store bus objects in model workspace)
busInfo = Simulink.Bus.createObject(param_idx);          % NOTE: struct value, no quotes
ParamIdxBus = evalin('base', busInfo.busName);
assignin('base','ParamIdxBus', ParamIdxBus);
evalin('base', ['clear ' busInfo.busName]);              % removes temp slBusX

% Create Bus object for cov_idx in BASE
busInfo = Simulink.Bus.createObject(cov_idx);
CovIdxBus = evalin('base', busInfo.busName);
assignin('base','CovIdxBus', CovIdxBus);
evalin('base', ['clear ' busInfo.busName]);
% 
% Put structs in base so Constant blocks can resolve values
% assignin('base','Inertia',Inertia);
% assignin('base','aircraft',aircraft);
% assignin('base','atmos',atmos);
% 
% ---------- Inertia Bus ----------
% busInfo = Simulink.Bus.createObject(Inertia);
% InertiaBus = evalin('base',busInfo.busName);
% assignin('base','InertiaBus',InertiaBus);
% evalin('base',['clear ' busInfo.busName]);
% 
% ---------- Aircraft Bus ----------
% busInfo = Simulink.Bus.createObject(aircraft);
% AircraftBus = evalin('base',busInfo.busName);
% assignin('base','AircraftBus',AircraftBus);
% evalin('base',['clear ' busInfo.busName]);
% 
% ---------- Atmos Bus ----------
% busInfo = Simulink.Bus.createObject(atmos);
% AtmosBus = evalin('base',busInfo.busName);
% assignin('base','AtmosBus',AtmosBus);
% evalin('base',['clear ' busInfo.busName]);
% 

mdl = 'Citation_FlightGear_v2';
mw  = get_param(mdl,'ModelWorkspace');


% assign the structs to the model workspace
assignin(mw,'Inertia',Inertia);
assignin(mw,'aircraft',aircraft);
assignin(mw,'atmos',atmos);

assignin(mw,'param_idx',param_idx);
assignin(mw,'cov_idx',cov_idx);