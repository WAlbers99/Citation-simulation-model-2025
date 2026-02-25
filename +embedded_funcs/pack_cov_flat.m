function P_flat = pack_cov_flat(P_cx,P_cy,P_cz,P_cl,P_cm,P_cn,reset_flag,param_idx,cov_idx)
%#codegen
%PACK_COV_FLAT Flatten and pack covariance matrices into one stacked vector.
%
% INPUTS:
%   P_cx..P_cn  : covariance matrices per channel
%   reset_flag  : either scalar (reset all) OR 6x1 logical vector:
%                [cx cy cz cl cm cn]
%   param_idx   : struct containing n_cx..n_cn (sizes)
%   cov_idx     : struct containing index ranges into flattened vector
%
% OUTPUT:
%   P_flat      : stacked flattened covariance vector

cov_reset = 10000;

% Preallocate output
P_flat = zeros(cov_idx.total_length,1);


% ---- CX ----
n = param_idx.n_cx;
if reset_flag(1)
    P_tmp = cov_reset * eye(n);
else
    P_tmp = P_cx;
end
P_flat(cov_idx.cx) = P_tmp(:);

% ---- CY ----
n = param_idx.n_cy;
if reset_flag(2)
    P_tmp = cov_reset * eye(n);
else
    P_tmp = P_cy;
end
P_flat(cov_idx.cy) = P_tmp(:);

% ---- CZ ----
n = param_idx.n_cz;
if reset_flag(3)
    P_tmp = cov_reset * eye(n);
else
    P_tmp = P_cz;
end
P_flat(cov_idx.cz) = P_tmp(:);

% ---- CL ----
n = param_idx.n_cl;
if reset_flag(4)
    P_tmp = cov_reset * eye(n);
else
    P_tmp = P_cl;
end
P_flat(cov_idx.cl) = P_tmp(:);

% ---- CM ----
n = param_idx.n_cm;
if reset_flag(5)
    P_tmp = cov_reset * eye(n);
else
    P_tmp = P_cm;
end
P_flat(cov_idx.cm) = P_tmp(:);

% ---- CN ----
n = param_idx.n_cn;
if reset_flag(6)
    P_tmp = cov_reset * eye(n);
else
    P_tmp = P_cn;
end
P_flat(cov_idx.cn) = P_tmp(:);

end