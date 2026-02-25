function [p_cx, p_cy, p_cz, p_cl, p_cm, p_cn] = unpack_params(params, param_idx)
%#codegen
% Split stacked parameter vector into coefficient groups


p_cx = params(param_idx.cx);
p_cy = params(param_idx.cy);
p_cz = params(param_idx.cz);
p_cl = params(param_idx.cl);
p_cm = params(param_idx.cm);
p_cn = params(param_idx.cn);

end