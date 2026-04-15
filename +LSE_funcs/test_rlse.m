

n_samples = 60;

noise = 0.1*randn(1,n_samples);

x = 1:n_samples;

x = x .* 10 / n_samples;

y = 0.5 + 0.2* x.^2 + 3 * x + noise;

covariance = 100 * eye(3);

x_storage = zeros(3,n_samples);

param = [0 ;0; 0];


lambda_k = 1;

i = 1;
h = [1 ;x(i) ;x(i) *x(i)];

sigma0 = 10;

for i=1:n_samples
    x_storage(:,i) = param;

    
    h = [1 ;x(i) ;x(i) *x(i)];

    y_ = y(i);
    
    if i > 0.2* n_samples
       y_ =y_ -0.2*x(i) + 4;
    end
    disp(lambda_k)
    [param, covariance, lse_gain] = LSE_funcs.Recursive_LSE(y_,h, param, lambda_k, covariance );
    lambda_k = LSE_funcs.forgetting_factor(h', lse_gain, y(i), param,sigma0,  0.25);
    % disp(param)
end


