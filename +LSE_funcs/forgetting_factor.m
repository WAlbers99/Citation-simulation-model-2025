function dynamic_forgetting_factor = forgetting_factor(a_k1,l_k1,y_k1,theta_k,sigma_0, min_val)
%FORGETTING_FACTOR Adaptive forgetting factor based on Fortescue method
% 	(AI docstring incomming for potential later use)
%   dynamic_forgetting_factor = FORGETTING_FACTOR(a_k1, l_k1, y_k1, ...
%                                                 theta_k, sigma_0)
%
%   Computes the adaptive forgetting factor λ(k+1) used in the Recursive
%   Least Squares (RLS) aerodynamic model identification algorithm of
%   AE4-311 (Fault Tolerant Flight Control assignment).
%
%   The implementation follows the Constant Information Content method
%   proposed by Fortescue et al., where the forgetting factor adapts
%   online using the innovation signal:
%A
%       λ(k+1) = 1 - (1/σ0) * (1 - a(k+1)*L(k+1)) * e(k+1)^2
%
%   with innovation:
%
%       e(k+1) = y(k+1) - a(k+1)*θ(k)
%
%   This adaptive forgetting factor increases parameter sensitivity after
%   failures or model changes, preventing the RLS parameters from freezing.
%
%   INPUTS:
%       a_k1    : Regression vector a(k+1)         [1×n]
%       l_k1    : Least-squares gain L(k+1)        [n×1]
%       y_k1    : Measured output at k+1           [scalar]
%       theta_k : Parameter estimate θ(k)          [n×1]
%       sigma_0 : Tuning parameter σ0 controlling adaptation aggressiveness
%                 Recommended range (assignment): 1 ≤ σ0 ≤ 10
%       min_val : Minimum value for the adaptive 
%   OUTPUT:
%       dynamic_forgetting_factor : Adaptive forgetting factor λ(k+1)
%
%#codegen

raw_dynamic_forgetting_factor = 1 - 1/sigma_0 * (1 - a_k1 * l_k1) * (y_k1 - a_k1 * theta_k)^2;

dynamic_forgetting_factor = max(min_val, raw_dynamic_forgetting_factor);

end

