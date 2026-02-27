function [p_k,P_cov_new, L_k] = Recursive_LSE_dynamic(y_k,h_k,p_k_min, L_old, sigma0, P_cov_old)
%#codegen

% calculate dynamic forgetting factor
lambda_k = LSE_funcs.forgetting_factor(h_k, L_old, y_k, p_k_min, sigma0 );

% calculate  LSE_GAIN
L_k = P_cov_old * h_k  / (h_k.' * P_cov_old * h_k  + lambda_k);

% update new parameter
p_k = p_k_min + L_k * (y_k -h_k.' * p_k_min);


% new covariance matrix
P_cov_new = (eye(length(h_k)) - L_k * h_k.') * P_cov_old / lambda_k;

end