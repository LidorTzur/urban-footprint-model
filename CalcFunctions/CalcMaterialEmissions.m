function [MaterialEmissionsByYear] = CalcMaterialEmissions(Data, MaterialAmounts, IncineratedAmounts)

% -------------------------------------------------------------------------
% FUNCTION: CalcMaterialEmissions
% PURPOSE:
%   Calculates annual CO2e emissions from materials, including:
%   - Production emissions
%   - Landfill emissions
%   - Recycling emissions
%   - Recycling credit (avoided emissions)
% -------------------------------------------------------------------------

%% === Extract table if input is a cell ===
if iscell(MaterialAmounts)
    MaterialAmounts = MaterialAmounts{1}; % unwrap from cell if needed
end

% (fixed 15.12.26) Incinerated waste is removed from the landfilled column before this function,
% but it was still produced and consumed, so it is added back to the production amount.
if nargin < 3 || isempty(IncineratedAmounts)
    IncineratedAmounts = zeros(height(MaterialAmounts), 1);
end

%% === Load coefficients (same for all years) ===
CoeffTable = Data.Materials_DataBase.WateAndRecycling_Coeff;
CoeffArray = CoeffTable{:,:}; % convert table to numeric matrix

RowNames = CoeffTable.Properties.RowNames;
ColNames = {'Production_tCO2e', 'Landfill_tCO2e', 'Recycling_tCO2e', 'Recycling_Benefit_tCO2e', 'Total_tCO2e'};

MaterialEmissionsByYear = array2table(zeros(length(RowNames), length(ColNames)),'RowNames', RowNames, 'VariableNames', ColNames);

%% === Calculate emissions per material ===
for i = 1:length(RowNames)
    EF_production = CoeffArray(i,1);
    %EF_recycling  = CoeffArray(i,2);
    EF_benefit    = CoeffArray(i,3);
    EF_landfill   = CoeffArray(i,4);

    prodAmount = MaterialAmounts{i,1} + MaterialAmounts{i,2} + IncineratedAmounts(i);
    recycleAmount = MaterialAmounts{i,2};
    landfillAmount = MaterialAmounts{i,1};

    ProductionEmis = prodAmount * EF_production;
    LandfillEmis   = landfillAmount * EF_landfill;
    % RecyclingEmis  = recycleAmount * EF_recycling;
    RecycleCredit  = recycleAmount * EF_benefit;

    % (fixed 15.12.26) Landfill emissions of non-organic waste were computed but not added to the total.
    % The thesis (Materials and Waste module, Tables 10-11) includes them, so they are added here.
    Total = ProductionEmis - RecycleCredit + LandfillEmis;

    MaterialEmissionsByYear{i, 'Production_tCO2e'} = ProductionEmis - RecycleCredit;
    MaterialEmissionsByYear{i, 'Landfill_tCO2e'}   = LandfillEmis;
    % MaterialEmissionsByYear{i, 'Recycling_tCO2e'}  = RecyclingEmis;
    MaterialEmissionsByYear{i, 'Recycling_tCO2e'}  = 0;
    MaterialEmissionsByYear{i, 'Recycling_Benefit_tCO2e'} = RecycleCredit;
    MaterialEmissionsByYear{i, 'Total_tCO2e'}      = Total;
end
end
