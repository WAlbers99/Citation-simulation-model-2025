function [mov_average, squares_buffer] = moving_square_average(innovation, const_n_samples, squares_buffer)
%#codegen
%Calculate the moving average as implemented of equation 1.10 in the
%assignment

% Move buffer and add new innovation to the start
squares_buffer(2:end) = squares_buffer(1:end-1);
squares_buffer(1) = innovation* innovation;

% Calculate moving average
mov_average = sum(squares_buffer)/const_n_samples;

end