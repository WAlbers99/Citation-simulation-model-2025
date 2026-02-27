function [acf_result,innovation_buffer] = acf_monitoring(innovation, k_gap, N_window, innovation_buffer)
%UNTITLED6 Summary of this function goes here
%   Detailed explanation goes here
%#codegen

% N_window = 50;
% k_gap = 5; % 0 < kgap 

% % make buffer to store innovation
% persistent innovation_buffer
% if isempty(innovation_buffer)
%     innovation_buffer = zeros(N_window,'like',innovation);
% end

% cycle buffer
innovation_buffer(2:end) =innovation_buffer(1:end-1);
innovation_buffer(1) = innovation;

% calculate the autocorrelation
n_loop = N_window - k_gap;
acf_result = 0;
for i=1:n_loop
    acf_result = acf_result + (innovation_buffer(i) * innovation_buffer(i + k_gap));
end
acf_result = acf_result / N_window;

end