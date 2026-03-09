

 s = tf('s');

 
 kp = 10;

 ki = 8*1/s;

 G = 1/s;

 C = kp + ki;
 C2 = kp;

 % sisotool(G, C)
H = G*C / (1+ G*C);
hold on
H2 = G*C2 / (1+ G*C2);
step(H,H2)
legend(["Ki=8" "Ki=0"])
grid on
xlim([0 3])
ylim([0 1.2])
title("Ideal plant response Kp=10");
hold off

exportgraphics(gcf,'ndi_ideal_controller.pdf','ContentType','vector')
