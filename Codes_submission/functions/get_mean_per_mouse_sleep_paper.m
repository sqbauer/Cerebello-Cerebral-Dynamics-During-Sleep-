function meanpermouse = get_mean_per_mouse_sleep_paper(values,mousenrs)

unique_mice = unique(mousenrs);
cc = 0;
for i=unique_mice
    cc = cc + 1;
    idx_to_use = find(mousenrs==i);
    if length(idx_to_use) == 1
        meanpermouse(cc) = values(idx_to_use);
    else
        meanpermouse(cc) = mean(values(idx_to_use),'omitnan');
    end
end
end