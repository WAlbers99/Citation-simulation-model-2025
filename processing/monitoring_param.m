clear all;

flight_type = 'baseline'; %baseline, failure
controller = 'ndi'; %rate, ndi, indi
file_path = "..\results\" + flight_type + "_"+ controller + "_controller.mat";
data = load(file_path);
data = data.data;
data_dynamic_forgettings = load("..\results\monitoring_baseline_adaptive_forgetting_factor_3.mat" );
data_dynamic_forgettings = data_dynamic_forgettings.data;
% indices for monitoring params
idx.cx =1; idx.cy = 4;
idx.cz =2; idx.cl = 5;
idx.cm =3; idx.cn = 6;
labels = ['Cx' 'Cz' "Cm" 'Cy' 'Cl' 'Cn'];

acf_monitoring = data.get("acf innovation").Values;
mov_square = data.get("mov_square_innovations").Values;
spectral = data.get("spectral_innovation").Values;
actuators_pos = data.get("Actuators actual").Values;
dynamic_forgetting = data_dynamic_forgettings.get("forgetting factor").Values;


failure_time = data.get("failure_signal").Values.Time(find(data.get("failure_signal").Values.Data ==1,1));
failure_time_dynamic = data_dynamic_forgettings.get("failure_signal").Values.Time(find(data_dynamic_forgettings.get("failure_signal").Values.Data ==1,1));




%%
fprintf('\n')



for i=2:7
    fig = figure(i);
    clf
    set(fig, 'Position', [100, 100, 600, 200]);    
    hold on
    
    plot(acf_monitoring.Time, acf_monitoring.Data(:,i-1), 'linewidth', 1.5)
    plot(mov_square.Time,         mov_square.Data(:,i-1), 'linewidth', 1.5)
    plot(spectral.Time,             spectral.Data(:,i-1), 'linewidth', 1.5)
    % xline(failure_time ,'--r', 'linewidth', 0.2)

    title(labels(i-1) )
    xlim([0 acf_monitoring.Time(end)])
    % xlim([failure_time-1,failure_time+1])
    

    max_value = max([max(acf_monitoring.Data(5 * 100:end,i-1)),max(mov_square.Data(5 * 100:end,i-1)), max(spectral.Data(5 * 100:end,i-1))] );

    ylim([0 max_value*1.1])
    xlabel('t (s)')
    ylabel('metric')
    legend( {'auto correlation' ,'Moving square',  'Spectral', 'Actuator failure'},'Location', "north")

    grid minor

    hold off

    t_wait = 15;
    ratio_acf = max(acf_monitoring.Data(t_wait* 100:end,i-1))/ max(acf_monitoring.Data(t_wait * 100:failure_time * 100,i-1));
    ratio_mov = max(    mov_square.Data(t_wait* 100:end,i-1))/     max(mov_square.Data(t_wait * 100:failure_time * 100,i-1));
    ratio_spec= max(      spectral.Data(t_wait* 100:end,i-1))/       max(spectral.Data(t_wait * 100:failure_time * 100,i-1));
    

    threshold_acf  =  max(acf_monitoring.Data(t_wait * 100:failure_time * 100,i-1));
    threshold_mov  =  max(    mov_square.Data(t_wait * 100:failure_time * 100,i-1));
    threshold_spec =  max(      spectral.Data(t_wait * 100:failure_time * 100,i-1));
       
    fprintf('%s, %.3e, %.3e, %.3e, ratio between peak failure and\n', labels(i-1) , ratio_acf, ratio_mov, ratio_spec )
    fprintf('%s, %.3e, %.3e, %.3e, max value before failure\n', labels(i-1), threshold_acf, threshold_mov, threshold_spec);
    exportgraphics(gcf, "Sensitivity_monitoring_params_" + labels(i-1) +  ".pdf")


    % xlim([failure_time-1,failure_time+1])
    % legend( {'auto correlation' ,'Moving square',  'Spectral', 'Actuator failure'},'Location', "northwest")
    % exportgraphics(gcf, "zoomed_Sensitivity_monitoring_params_" + labels(i-1) +  ".pdf")



end
fprintf('\n')




%% dynamic forgetting factor


clf
hold on
for i=1:6

figure(7+i)
set(gcf, 'Position', [100, 100, 650, 200]);    
plot(dynamic_forgetting.Time, dynamic_forgetting.Data(:,i), 'LineWidth',1.5)



xline(failure_time_dynamic ,'--r', 'linewidth', 0.2)

ylim([min(dynamic_forgetting.Data(:,i)) , 1])
xlim([0 dynamic_forgetting.Time(end)])
xlabel('t (s)')
ylabel('Forgetting factor')
legend([labels(i) 'failure'],'Location', "south" , "Orientation",'Horizontal')
grid minor
hold off
exportgraphics(gcf, "Sensitivity_dynamic_forgetting_factor_" + labels(i) +  ".pdf")
xlim([failure_time-1,failure_time+1])
exportgraphics(gcf, "zoomed_Sensitivity_dynamic_forgetting_factor_" + labels(i) +  ".pdf")

end



