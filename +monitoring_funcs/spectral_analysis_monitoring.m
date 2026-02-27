function [variance, innovation_buffer] = spectral_analysis_monitoring(innovation, N_window, innovation_buffer)
%UNTITLED2 Summary of this function goes here
%   Detailed explanation goes here
%#codegen


% N_window = 50;


% make buffer to store innovation
% persistent innovation_buffer
% if isempty(innovation_buffer)
%     innovation_buffer = zeros(N_window,1);
% end

% cycle buffer
innovation_buffer(2:end) =innovation_buffer(1:end-1);
innovation_buffer(1) = innovation;

% calculate the moving average
mov_average = sum(N_window) / N_window;

% calculate the variance
diff = innovation_buffer - mov_average;
variance = sum(diff .* diff) / (N_window -1);

end