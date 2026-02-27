

n_samples = 15;

noise = 0.001*randn(1,n_samples);

x = 1:n_samples;

x = x .* 10 / n_samples;

y = 0.5 + 0.2* x.^2 + 3 * x + noise;

covariance = 100 * eye(3);

x_storage = zeros(3,n_samples);

param = [0 ;0; 0];


lse_gain = [0 ;0 ; 0];

i = 1;
h = [1 ;x(i) ;x(i) *x(i)];

sigma0 = 10;

for i=1:n_samples
    x_storage(:,i) = param;
    h = [1 ;x(i) ;x(i) *x(i)];
    
    lambda_k = LSE_funcs.forgetting_factor(h', lse_gain, y(i), param,sigma0);
    
    lambda_k = max(0.25, lambda_k)

    [param, covariance, lse_gain] = LSE_funcs.Recursive_LSE(y(i),h, param, lambda_k, covariance );
end


