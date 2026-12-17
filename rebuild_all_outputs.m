function rebuild_all_outputs()
% rebuild_all_outputs
% מייצר מחדש את כל טבלאות הסיכום והגרפים של התזה מתוך AllCities.mat.
% כל סקריפט רץ בנפרד: אם אחד נכשל, השאר ממשיכים, ובסוף מודפסת רשימה של מה עבד ומה לא.
% להריץ מתיקיית הפרויקט הראשית (NewVersionCities_Partial).

    createPath;
    fprintf('Loading AllCities.mat...\n');
    S = load('AllCities.mat', 'AllCities');

    scripts = {
        % טבלאות סיכום
        'Generate_Summary_Tables_new'
        % תמונת מצב 2019
        'Plot_BaseSnapshot'
        'Plot_BaseSnapshot_Sectors'
        'Plot_BaseSnapshot_Sectors_LG'
        'Population_Plot'
        % תחזיות ותרחישים
        'Plot_Total_Emissions_Over_Time'
        'Plot_Total_Emissions_Over_Time_Capita'
        'Plot_Emissions_By_Sector_LG'
        'Plot_Emissions_By_Sector_Clusters'
        'Plot_All_By_Sector_Clusters'
        'OverAll_Sum_Clusters'
        % בדיקות סוגי הערים
        'Plot_Typology_KruskalWallis'
        'Plot_Typology_Clustering'
        % ניתוח רגישות
        'Plot_Longitudinal_Elasticity_Trends'
        'Plot_DualHorizon_Elasticity_Normalized'
        'Plot_Figure14_LeverRankInstability'
        };

    status = cell(numel(scripts), 2);
    for k = 1:numel(scripts)
        fprintf('\n==== [%d/%d] %s ====\n', k, numel(scripts), scripts{k});
        try
            run_one(scripts{k}, S.AllCities);
            status(k, :) = {scripts{k}, 'OK'};
        catch ME
            status(k, :) = {scripts{k}, ['FAILED: ' ME.message]};
            fprintf(2, '  FAILED: %s\n', ME.message);
        end
        close all force;
    end

    fprintf('\n================ Summary ================\n');
    for k = 1:size(status, 1)
        fprintf('%-42s %s\n', status{k, 1}, status{k, 2});
    end
    fprintf('\nNot included (run manually if needed): generate_figure_9 (shows the figure without saving), spearman (hard-coded data).\n');
end

function run_one(scriptName__, AllCities) %#ok<INUSD>
    % כל סקריפט רץ בסביבה נפרדת, כך ש-clearvars בתוכו לא פוגע בלולאה
    eval(scriptName__);
end
