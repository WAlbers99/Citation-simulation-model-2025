function [p_k,P_cov_new] = Recursive_LSE_dynamic(y_k,h_k,p_k_min, lambda_k_old, sigma0, P_cov_old)
%RECURSIVE_LSE Recursive Least Squares parameter update for aerodynamic ID
%   (AI docstring for later use)
%   [p_k, P_cov_new] = RECURSIVE_LSE(y_k, h_k, p_k_min, lambda_k, P_cov_old)
%
%   Performs one update step of the Recursive Least Squares Estimator (RLS)
%   used to estimate aerodynamic coefficients online in the AE4-311 slide
%   adaptive NDI
%   Fault Tolerant Flight Control assignment.
%
%   The estimator assumes a regression model of the form:
%
%       y_k = h_k^T * p
%
%   where y_k is the measured aerodynamic quantity and h_k is the regression
%   vector constructed from flight states and control inputs.
%
%   The algorithm follows the standard RLS formulation:
%
%       Gain update:
%           L_k = P_{k-1} h_k * (h_k^T P_{k-1} h_k + λ_k)^{-1}
%
%       Parameter update:
%           p_k = p_{k-1} + L_k (y_k - h_k^T p_{k-1})
%
%       Covariance update:
%           P_k = (I - L_k h_k^T) P_{k-1} / λ_k
%
%   INPUTS:
%       y_k        : Measured output at time k (scalar)
%       h_k        : Regression vector at time k (n×1)
%       p_k_min    : Previous parameter estimate p(k−1) (n×1)
%       lambda_k   : Forgetting factor λ(k), 0 < λ ≤ 1
%       P_cov_old  : Previous covariance matrix P(k−1) (n×n)
%
%   OUTPUTS:
%       p_k        : Updated parameter estimate p(k)
%       P_cov_new  : Updated covariance matrix P(k)
%
%   A
%#codegen


% calculate old
L_k = P_cov_old * h_k  / (h_k.' * P_cov_old * h_k  + lambda_k_old);

% calculate dyanmi

% update new parameter
p_k = p_k_min + L_k * (y_k -h_k.' * p_k_min);

lambda = LSE_funcs.forgetting_factor()

% new covariance matrix
P_cov_new = (eye(length(h_k)) - L_k * h_k.') * P_cov_old / lambda_k_old;

end