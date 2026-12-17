% export_thesis_numbers.m
% מייצא מתוך AllCities.mat את כל הטבלאות שצריך למספרים בתזה:
% מים לפי מקור, שטח לפי רכיב, פליטות לפי מגזר ואוכלוסיית המודל,
% לכל עיר, לכל תרחיש ולכל שנה.
% לא משנה שום קובץ של המודל. כותב קובץ אחד:
%   Results_Plots\Thesis_Numbers_Export.xlsx
% להריץ מתיקיית הפרויקט הראשית (NewVersionCities_Partial).

createPath;
if ~exist('AllCities', 'var')
    S = load('AllCities.mat', 'AllCities');
    AllCities = S.AllCities;
end

cities = fieldnames(AllCities);
scenNames = {'BAU', 'Moderate', 'Advanced'};
rdbNames  = {'BAU_RDB', 'Moderate_RDB', 'Advanced_RDB'};
tblBases  = {'WaterSum', 'AreaSum', 'TotalEmission', 'TotalEmissionSum'};

City = {}; Scenario = {}; TableName = {}; RowName = {}; Year = []; Value = [];

for c = 1:numel(cities)
    C = AllCities.(cities{c});
    for s = 1:3
        if ~isfield(C, rdbNames{s}), continue; end
        RDB = C.(rdbNames{s});

        % טבלאות התוצאה (המספר בסוף השם = מספר התרחיש)
        for t = 1:numel(tblBases)
            nm = [tblBases{t}, num2str(s)];
            if ~isfield(RDB, nm) && ~isprop(RDB, nm), continue; end
            T = RDB.(nm);
            vn = T.Properties.VariableNames;
            rn = T.Properties.RowNames;
            if isempty(rn)
                rn = arrayfun(@(k) sprintf('row%d', k), (1:height(T))', 'UniformOutput', false);
            end
            for j = 1:numel(vn)
                yr = str2double(regexp(vn{j}, '\d{4}', 'match', 'once'));
                if isnan(yr), continue; end
                col = T{:, j};
                if iscell(col), col = cellfun(@double, col); end
                for k = 1:height(T)
                    City{end+1,1} = cities{c}; Scenario{end+1,1} = scenNames{s};
                    TableName{end+1,1} = nm; RowName{end+1,1} = rn{k};
                    Year(end+1,1) = yr; Value(end+1,1) = double(col(k));
                end
            end
        end

        % אוכלוסיית המודל (במיליונים)
        P = RDB.population;
        yrs = P{2,:}; pops = P{3,:};
        if iscell(yrs),  yrs  = cellfun(@str2double, yrs);  end
        if iscell(pops), pops = cellfun(@str2double, pops); end
        for j = 1:numel(yrs)
            City{end+1,1} = cities{c}; Scenario{end+1,1} = scenNames{s};
            TableName{end+1,1} = 'population'; RowName{end+1,1} = 'million';
            Year(end+1,1) = yrs(j); Value(end+1,1) = pops(j);
        end
    end
end

out = table(City, Scenario, TableName, RowName, Year, Value);
outFile = fullfile('Results_Plots', 'Thesis_Numbers_Export.xlsx');
if exist(outFile, 'file'), delete(outFile); end
writetable(out, outFile);
fprintf('נכתבו %d שורות לקובץ %s\n', height(out), outFile);
