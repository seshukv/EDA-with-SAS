/**Creating a permanent library**/
libname custom '.';

/**Importing the 6 Datasets of 2016,2017,2018,2019,2020 and 2021**/
proc import datafile= "AddisAbabaCentral_PM2.5_2016_YTD.csv"
                 out= custom.aac_2016(rename=('Date (LT)'n= DateLT 'NowCast Conc.'n = NowCastConc 
                 'AQI Category'n=AQI_Category 
                 'Raw Conc.'n=RawConc 'Conc. Unit'n= ConcUnit 'QC Name'n=QC_Name))
                 dbms=csv
                 replace;
                 guessingrows= max;
    run;   
    
proc import datafile= "AddisAbabaCentral_PM2.5_2017_YTD.csv"
                 out= custom.aac_2017(rename=('NowCast Conc.'n = NowCastConc 'AQI Category'n=AQI_Category 
                 'Raw Conc.'n=RawConc 'Conc. Unit'n= ConcUnit 'QC Name'n=QC_Name 'Date (LT)'n= DateLT))
                 dbms=csv
                 replace;
                 guessingrows= max;
    run;  
    
proc import datafile= "AddisAbabaCentral_PM2.5_2018_YTD.csv"
                 out= custom.aac_2018(rename=('NowCast Conc.'n = NowCastConc 'AQI Category'n=AQI_Category 
                 'Raw Conc.'n=RawConc 'Conc. Unit'n= ConcUnit 'QC Name'n=QC_Name 'Date (LT)'n= DateLT))
                 dbms=csv
                 replace;
                 guessingrows= max;
    run;    
    
proc import datafile= "AddisAbabaCentral_PM2.5_2019_YTD.csv"
                 out= custom.aac_2019(rename=('NowCast Conc.'n = NowCastConc 'AQI Category'n=AQI_Category 
                 'Raw Conc.'n=RawConc 'Conc. Unit'n= ConcUnit 'QC Name'n=QC_Name 'Date (LT)'n= DateLT))
                 dbms=csv
                 replace;
                 guessingrows= max;
    run;    
    
proc import datafile= "AddisAbabaCentral_PM2.5_2020_YTD.csv"
                 out= custom.aac_2020(rename=('NowCast Conc.'n = NowCastConc 'AQI Category'n=AQI_Category 
                 'Raw Conc.'n=RawConc 'Conc. Unit'n= ConcUnit 'QC Name'n=QC_Name 'Date (LT)'n= DateLT))
                 dbms=csv
                 replace;
                 guessingrows= max;
    run;    
    
proc import datafile= "AddisAbabaCentral_PM2.5_2021_YTD.csv"
                 out= custom.aac_2021(rename=('NowCast Conc.'n = NowCastConc 'AQI Category'n=AQI_Category 
                 'Raw Conc.'n=RawConc 'Conc. Unit'n= ConcUnit 'QC Name'n=QC_Name 'Date (LT)'n= DateLT))
                 dbms=csv
                 replace;
                 guessingrows= max;
    run;   
    
    
/*Merging the 6 datasets*/    
data custom.aac_master (drop = Site Parameter ConcUnit Duration);
	set
	custom.aac_2016
	custom.aac_2017
	custom.aac_2018
	custom.aac_2019
	custom.aac_2020
	custom.aac_2021;     
    run;  
    
    
/*checking for the count of missing values*/
PROC SQL;
Select count(*) as missing_values
FROM custom.aac_master
WHERE NowCastConc eq -999 OR RawConc eq -999 OR AQI eq -999;

/*code to fix missing values*/
PROC SQL;
delete from custom.aac_master 
WHERE NowCastConc eq -999 OR RawConc eq -999 OR AQI eq -999;

/*checking for accuracy of the variables in the master dataset*/
ods noproctitle;
ods graphics / imagemap=on;

proc means data=custom.aac_master chartype mean std min max n vardef=df;
	var Year Month Day Hour NowCastConc AQI RawConc;
	title 'Accuracy check for master Data set';
run;

/*checking for the count of out of range values*/
PROC SQL;
Select Count(*) as negative_values
FROM custom.aac_master
WHERE (NowCastConc<0 OR RawConc<0 OR AQI<0);
quit;

/*code to fix out of range values*/
PROC SQL;
delete from custom.aac_master
where (NowCastConc<0 OR RawConc<0 OR AQI<0);
quit;

/*checking for accuracy issues to spot any wrong labelling of AQI levels*/  
PROC SQL;
Select AQI, AQI_Category
from custom.aac_master
where AQI>=0 AND AQI<=50 AND NowCastConc >= 0 AND NowCastConc <= 12.0 AND 
AQI_Category ne 'Good';

Select AQI, AQI_Category
from custom.aac_master
where AQI>=51 AND AQI<=100 AND NowCastConc >= 12.1 AND NowCastConc <= 35.4 AND 
AQI_Category ne 'Moderate';

Select AQI, AQI_Category
from custom.aac_master
where AQI>=101 AND AQI<=150 AND NowCastConc >= 35.5 AND NowCastConc <= 55.4 AND 
AQI_Category ne 'Unhealthy for Sensitive Groups';

Select AQI, AQI_Category
from custom.aac_master
where AQI>=151 AND AQI<=200 AND NowCastConc >= 55.5 AND NowCastConc <= 150.4 AND 
AQI_Category ne 'Unhealthy'; 

Select AQI, AQI_Category
from custom.aac_master
where AQI>=201 AND AQI<=300 AND NowCastConc >= 150.5 AND NowCastConc <= 250.4 AND 
AQI_Category ne 'Very Unhealthy';

Select AQI, AQI_Category
from custom.aac_master
where AQI>=301 AND NowCastConc >= 250.5 and AQI_Category ne 'Hazardous';

Select AQI, AQI_Category
from custom.aac_master
where AQI>=301 AND NowCastConc >= 250.5 and AQI_Category ne 'Hazardous';
QUIT;

/*Code to find duplicate timestamp records*/
PROC SQL;
SELECT DateLT, COUNT(DateLT) as Count
FROM custom.aac_master
GROUP BY DateLT
HAVING COUNT(DateLT)>1;
Quit;

/*Code to delete multiple records with same timestamp*/
PROC SQL;
delete from custom.aac_master 
where Year = 2017 AND Month = 3 AND Day = 12 AND Hour = 3;

delete from custom.aac_master 
where Year = 2018 AND Month = 3 AND Day = 11 AND Hour = 3;

delete from custom.aac_master 
where Year = 2019 AND Month = 3 AND Day = 10 AND Hour = 3;
quit;  

/*Selecting values for every 6 hours*/
Data custom.aac_master;
set custom.aac_master;
where Hour IN (0,6,12,18);
run;

/*Monthly Boxplots to compare Air Pollution on yearly basis*/
ods graphics / reset width=6.4in height=4.8in imagemap;

proc sgplot data=CUSTOM.AAC_MASTER;
	vbox AQI / category=Month;
	where year eq 2016;
	yaxis grid;
	title '2016 monthly comparison';

proc sgplot data=CUSTOM.AAC_MASTER;
	vbox AQI / category=Month;
	where year eq 2017;
	yaxis grid;
	title '2017 monthly comparison';

proc sgplot data=CUSTOM.AAC_MASTER;
	vbox AQI / category=Month;
	where year eq 2018;
	yaxis grid;
	title '2018 monthly comparison';

proc sgplot data=CUSTOM.AAC_MASTER;
	vbox AQI / category=Month;
	where year eq 2019;
	yaxis grid;
	title '2019 monthly comparison';

proc sgplot data=CUSTOM.AAC_MASTER;
	vbox AQI / category=Month;
	where year eq 2020;
	yaxis grid;
	title '2020 monthly comparison';

proc sgplot data=CUSTOM.AAC_MASTER;
	vbox AQI / category=Month;
	where year eq 2021;
	yaxis grid;
	title '2021 monthly comparison';
run;
ods graphics / reset;
    
/*Boxplots to compare Air Pollution on yearly basis*/ 
PROC SGPLOT  DATA = custom.aac_master;
   VBOX AQI 
   / category = Year;

   title 'AQI Compared yearly';
RUN;    
 
/*Histograms to compare Air Pollution on yearly basis*/ 
proc sgplot data=custom.aac_master;
    histogram AQI / group=year transparency=0.3;
    where year = 2016;
    density AQI / type=kernel; 

proc sgplot data=custom.aac_master;
    histogram AQI/group=year transparency=0.3;
    where year = 2017;
    density AQI / type=kernel; 

proc sgplot data=custom.aac_master;
    histogram AQI / group=year transparency=0.3;
    where year = 2018;
    density AQI / type=kernel; 

proc sgplot data=custom.aac_master;
    histogram AQI / group=year transparency=0.3;
    where year = 2019;
    density AQI / type=kernel; 

proc sgplot data=custom.aac_master;
    histogram AQI / group=year transparency=0.3;
    where year = 2020;
    density AQI / type=kernel; 

proc sgplot data=custom.aac_master;
    histogram AQI / group=year transparency=0.3;
    where year = 2021;
    density AQI / type=kernel; 
    
proc sgplot data=custom.aac_master;
    histogram AQI / group=year transparency=0.5;    
run;

