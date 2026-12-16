*MULTIPLE LINEAR REGRESSION; 

*Run library command; 
libname s3a3 ".";
run; 

*Import csDATA.csv into S3A3 library; 
/* sample rows standing in for the CSV read by PROC IMPORT */
data s3a3.csData;
  input GPA HSM SATM;
  datalines;
3.02 6 679
2.89 10 453
3.15 9 629
2.72 7 624
2.37 6 580
3.66 10 554
3.22 7 659
2.46 6 609
2.84 5 703
2.4 5 658
3.13 8 731
3.23 9 496
3.04 8 588
2.91 7 607
2.81 5 609
3.02 7 662
2.77 7 550
3.4 8 554
2.94 8 530
2.78 5 657
3.35 7 685
2.14 6 457
2.56 6 653
3.59 9 639
2.51 6 524
2.75 6 716
2.32 5 505
2.49 6 604
2.65 5 697
3.09 9 648
;
run;
 

*Correlation Plot ( y=GPA, x1=HSM, x2=SATM); 
proc corr data=s3a3.csdata plots=matrix(histogram); 
 Var GPA HSM SATM;
run;

*We don't see much of a linear relationship between gpa and the covariates (most likely due to difference in magnitude of the data); 
*In reality, we probably should standardize the data but we will ignore it here;  

*Multiple linear regression using formulas (similar to question 2 in assignment)
*X,Y and inv_xtx are GIVEN TO YOU in the assignment but we have to create ours for this dataset;
*Follow previous tutorial on PROC IML; 

*Use formulas from lecture 8 for question 2; 

*Create X matrix; 
PROC IML; 
USE s3a3.csdata;
read all;

*Combine covariates into a matrix X;
x1x2 = HSM ||SATM;
nx = nrow(x1x2); *Number of rows;
px = ncol(x1x2); *Number of columns; 

*Create the column vectors of 1 and combine it was x1x2; 
b0 = repeat({1},nx,1); *what you want repeated, nrow, ncol;
x = b0 || x1x2;
print x;

*Create y vector; 
y = GPA; 
print y; 

*Create xtx_inv; 
xtx_inv = inv(t(x)*x); 
print xtx_inv;

*What is the regression line (find b0, b1, b2)?
*Refer to lecture 8 for formulas; 
betas = xtx_inv * t(x) * y; 
beta0 = betas[1,1];
beta1 = betas[2,1];
beta2 = betas[3,1];
print betas beta0 beta1 beta2;

*Find a 99% CI for b1.hat; 
*Formula on lecture 8 pg 22;

*Find sigmahat_square; 
e = y-x*betas;
sigmahat_square = t(e)*e / (nx-px-1);

*cov-var matrix of the betas ; 
cv_matrix = sigmahat_square*xtx_inv; 
print cv_matrix; *recall variance of betas is on the diagonal; 

*standard error of beta1;
sebeta1 = sqrt(cv_matrix[2,2]); 
print sebeta1;

*Lower/Upper Bound; 
alpha=0.01;
CILB = beta1-abs(Quantile("T",alpha/2,nx-px-1))*sebeta1; 
CIUB = beta1+abs(Quantile("T",alpha/2,nx-px-1))*sebeta1; 
print CILB CIUB;

*Create to table to view our results; 
VariableName=shape({HSM},1,1); *place orderly as in x; 
print VariableName beta1 sebeta1 CILB CIUB; 

quit; 

*Now using SAS: EASY WAY; 
PROC REG data=s3a3.csdata plots=none;
	 title "Mutiple Linear Regression Model -- Computer Science Data";
     model GPA = HSM SATM/CLB alpha=0.01;
run;

*Compare our results from before to the parameter estimates table for beta1! 

PREDICTIONS;
*Predict GPA if HSM=9 and SATM=600; 

Data s3a3.newScores;
Input HSM SATM;
Datalines;
9 600
;

Data s3a3.NewCS;
Set s3a3.newScores s3a3.csdata (keep=GPA HSM SATM);

PROC REG Data=s3a3.NewCS plots=none noprint;
Model GPA = HSM SATM/ alpha=0.01;
OUTPUT Out=s3a3.cspred (where=(GPA=.))
   Predicted=PredGPA
   LCLM=LowerCI
   UCLM=UpperCI
   LCL=LowerPI
   UCL=UpperPI;
run;
quit;

proc print data=s3a3.cspred; 
run; 



















