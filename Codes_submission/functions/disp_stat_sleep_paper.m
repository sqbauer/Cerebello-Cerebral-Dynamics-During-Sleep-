function disp_stat_sleep_paper(values,stringtoadd)
mean_values = mean(values,'omitnan');
num_obs = length(find(~isnan(values)));
sem_values = std(values,'omitnan')./sqrt(num_obs);
if nargin ==2
disp([stringtoadd,' - Mean <',num2str(mean_values),'> +/- sem <', num2str(sem_values),'>'])
else
disp(['Mean <',num2str(mean_values),'> +/- sem <', num2str(sem_values),'>'])
end
end
