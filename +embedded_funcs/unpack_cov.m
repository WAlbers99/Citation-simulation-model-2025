function [P_cx,P_cy,P_cz,P_cl,P_cm,P_cn] = unpack_cov(P_flat,param_idx,cov_idx)
%#codegen
%UNPACK_COV_FLAT Unpack flattened stacked covariance vector into matrices.
%
% INPUTS:
%   P_flat     : stacked flattened covariance vector (column)
%   param_idx  : struct containing n_cx..n_cn (matrix sizes)
%   cov_idx    : struct containing index ranges into P_flat
%
% OUTPUTS:
%   P_cx..P_cn : covariance matrices per channel

% ---- CX ----
n = param_idx.n_cx;
P_cx = reshape(P_flat(cov_idx.cx), n, n);

% ---- CY ----
n = param_idx.n_cy;
P_cy = reshape(P_flat(cov_idx.cy), n, n);

% ---- CZ ----
n = param_idx.n_cz;
P_cz = reshape(P_flat(cov_idx.cz), n, n);

% ---- CL ----
n = param_idx.n_cl;
P_cl = reshape(P_flat(cov_idx.cl), n, n);

% ---- CM ----
n = param_idx.n_cm;
P_cm = reshape(P_flat(cov_idx.cm), n, n);

% ---- CN ----
n = param_idx.n_cn;
P_cn = reshape(P_flat(cov_idx.cn), n, n);

end