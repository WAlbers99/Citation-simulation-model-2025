function params = pack_params(p_cx,p_cy,p_cz,p_cl,p_cm,p_cn, param_idx)
%#codegen
% Pack aerodynamic parameter groups into single stacked vector
%
% INPUTS:
%   p_cx,p_cy,p_cz,p_cl,p_cm,p_cn : parameter subvectors
%   param_idx : struct with index fields
%
% OUTPUT:
%   params : stacked parameter vector

% ---- preallocate fixed size vector ----
n_total = param_idx.cn(end);   % laatste index = totale lengte
params  = zeros(n_total,1);

% ---- assign slices ----
params(param_idx.cx) = p_cx;
params(param_idx.cy) = p_cy;
params(param_idx.cz) = p_cz;
params(param_idx.cl) = p_cl;
params(param_idx.cm) = p_cm;
params(param_idx.cn) = p_cn;

end