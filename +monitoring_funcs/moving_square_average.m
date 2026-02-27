function [mov_average, squares_buffer] = moving_square_average(innovation, n_samples, squares_buffer)
%#codegen
%Calculate the moving average as implemented of equation 1.10 in the
%assignment
% 

% make buffer to calculate moving average 
% proper range is 25-100 according to assignment
% n_samples = 50;
% persistent squares_buffer
% if isempty(squares_buffer)
%     squares_buffer = zeros(n_samples,1);
% end

% Move buffer and add new innovation to the start
squares_buffer(2:end) = squares_buffer(1:end-1);
squares_buffer(1) = innovation* innovation;

% Calculate moving average
mov_average = sum(squares_buffer)/n_samples;

end