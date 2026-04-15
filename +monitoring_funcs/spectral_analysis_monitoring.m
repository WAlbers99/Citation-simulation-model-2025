function [variance, innovation_buffer] = spectral_analysis_monitoring(innovation, const_N_window, innovation_buffer)
%spectral_analysis_monitoring
%   Calclated the variance of the innovation
%#codegen

% cycle buffer
innovation_buffer(2:end) =innovation_buffer(1:end-1);
innovation_buffer(1) = innovation;

% calculate the moving average
mov_average = sum(innovation_buffer) / const_N_window;

% calculate the variance
diff = innovation_buffer - mov_average;
variance = sum(diff .* diff) / (const_N_window -1);

end