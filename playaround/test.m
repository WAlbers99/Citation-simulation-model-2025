clc
clear

% Example aerodynamic coefficients
b = 10.5;      % wingspan
c = 2.2;       % mean aerodynamic chord

clda = 0.08;   % Cl_delta_a
cldr = 0.02;   % Cl_delta_r
cnda = -0.06;  % Cn_delta_a
cndr = 0.09;   % Cn_delta_r
cmde = -1.1;   % Cm_delta_e

% Your formulation

bden_asym = b * (clda* cndr - cldr * cnda);
cu_inv =  [cndr/bden_asym, 0 , -cldr/bden_asym;
            0, 1/(c*cmde), 0;
            -cnda/bden_asym, 0 , clda/bden_asym];

cu = [b*clda, 0, b * cldr;
      0 , c*cmde, 0;
      b*cnda, 0, b*cndr];

cu_inv2 = inv(cu);

disp('Analytical inverse:')
disp(cu_inv)

disp('MATLAB inverse:')
disp(cu_inv2)

disp('Difference:')
disp(cu_inv - cu_inv2)

disp('Check cu * cu_inv (should be identity):')
disp(cu * cu_inv)

disp('Frobenius norm difference:')
disp(norm(cu_inv - cu_inv2,'fro'))