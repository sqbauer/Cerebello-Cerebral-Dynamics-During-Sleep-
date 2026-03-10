function [mean_matrix, std_matrix, matrix] = GetMeanFromSnippetCell(input_cell)
mean_matrix = [];
std_matrix = [];
matrix = [];
if isempty(input_cell)
    return
end

del_index = [];
for i=1:length(input_cell)
    if isempty(input_cell{i})
        del_index = [del_index,i];
    end
end
input_cell(del_index) = [];
matrix = NaN(length(input_cell),size(input_cell{1},1),size(input_cell{1},2));
for i=1:length(input_cell)
    try
    matrix(i,:,:) = input_cell{i};
    catch
    end
end
mean_matrix = squeeze(mean(matrix,1,'omitnan'));
std_matrix = squeeze(std(matrix,1,'omitnan'));

end