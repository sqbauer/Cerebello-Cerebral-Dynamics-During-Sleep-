function z_score = convert_to_z_score(signal,random_matrix)
mean_random_matrix = mean(random_matrix,'omitnan');
std_random_matrix = std(random_matrix,'omitnan');
z_score = (signal-mean_random_matrix)./std_random_matrix;
end