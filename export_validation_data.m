% export_validation_data.m
% יצוא תחזית המודל (מצב קיים) לשנים 2019, 2023 ו-2024, לצורך תיקוף מול הנתונים שמידד שלח.
% לא משנה שום קובץ של המודל ולא את AllCities.mat. כותב קובץ אחד:
%   Results_Plots\Validation_Model_BAU.xlsx
% להריץ אחרי שההרצה של MainSystem מסתיימת.

createPath;
valCities = {
    "Tlv"           , "Data\Tlv.xlsx"           , "Scenarios_Tlv.xlsx"
    "RishonLeZion"  , "Data\RishonLeZion.xlsx"  , "Scenarios_Rishon.xlsx"
    "BeerSheva"     , "Data\BeerSheva.xlsx"     , "Scenarios_BeerSheva.xlsx"
    "BeitShemesh"   , "Data\BeitShemesh.xlsx"   , "Scenarios_BeitShemesh.xlsx"
    "Modiin"        , "Data\Modiin.xlsx"        , "Scenarios_Modiin.xlsx"
    "Afula"         , "Data\Afula.xlsx"         , "Scenarios_Afula.xlsx"
    "Raanana"       , "Data\Raanana.xlsx"       , "Scenarios_Raanana.xlsx"
    "Hadera"        , "Data\Hadera.xlsx"        , "Scenarios_Hadera.xlsx"
    "KiryatGat"     , "Data\KiryatGat.xlsx"     , "Scenarios_KiryatGat.xlsx"
    "MazkeretBatya" , "Data\MazkeretBatya.xlsx" , "Scenarios_MazkeretBatya.xlsx"
    };
valYears = [2019 2023 2024];
valRows = {};

for cc = 1:size(valCities, 1)
    cityCode      = valCities{cc, 1};
    excelFile     = valCities{cc, 2};
    scenariosFile = valCities{cc, 3};
    fprintf('Validation export: %s\n', cityCode);
    preparation;   % טוען את DataBase ואת ScenariosAndValues של העיר

    % מצב קיים (עמודה 4), בדיוק כמו ב-runningSteps
    FT  = AllButOneChangesByScenarios(DataBase, 0, Years, ScenariosAndValues{:, 4}, 'MileStones', false);
    pop = populationCal(FT);
    [ElecT, TransT, VehCell] = ConsumptionChanges(DataBase, FT, Years, pop, 1);
    scenArr  = table2array(FT);
    lossRatio = DataBase.Electricity_DataBase.ElectricityLossRatio;

    for yy = valYears
        t = yy - BaseYear + 1;
        % חשמל כמו ב-FullScenario: צריכה לנפש (שורה 2) וחיסכון (שורה 8). מחלקים בהפסדי הרשת כדי לקבל צריכה בפועל
        homeKWh = ElecT{1, t} * scenArr(2, t) * scenArr(8, t) / lossRatio;
        commKWh = ElecT{2, t} * scenArr(2, t) * scenArr(8, t) / lossRatio;
        carVKT  = TransT{2, t};
        allVKT  = TransT{9, t};
        carQty  = VehCell{t}{'Quantity', 'Car'};
        popVal  = scenArr(1, t);   % מקדם גידול האוכלוסייה ביחס ל-2019
        valRows(end+1, :) = {char(cityCode), yy, popVal, homeKWh, commKWh, carVKT, allVKT, carQty}; %#ok<SAGROW>
    end
end

valTable = cell2table(valRows, 'VariableNames', ...
    {'City', 'Year', 'PopFactor_vs2019', 'Home_kWh', 'Commercial_kWh', 'Car_VKT_km', 'All_VKT_km', 'Car_Quantity'});
outFile = fullfile(pwd, 'Results_Plots', 'Validation_Model_BAU.xlsx');
if exist(outFile, 'file'), delete(outFile); end
writetable(valTable, outFile);
fprintf('Saved: %s\n', outFile);
