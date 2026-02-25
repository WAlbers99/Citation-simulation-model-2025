
dt = 0.1;
N_samples = 1000 ; 


t = 0:(N_samples - 1);
t = t* dt;

y = sin(t);

result = zeros(N_samples,1);
for i=1:N_samples
    result(i) = acf_monitoring(y(i));
end

figure(1)
clear figure
hold on
plot(t,y)
plot(t,result)
title("Moving average")
legend('raw', 'moving square average');
hold off




% plot(t,result)
