function SPM12_Preprocess_GA_match_dHCP_dim(varargin)
% Input Format: SPM8_Preprocess_Full(T1FileDir,EPIFileDir)
% T1FileDir can be either the director to the T1 image file  or 
% the director to the folder which contains T1 image.
% addpath(genpath('/autofs/space/maki6_001/users/yitien/toolbox_yitien'))
addpath('L:\SPM_scripts')

%     AnatFile = cellstr(ls('*.dcm'));
%     if isempty(AnatFile{1})
%         AnatFile = cellstr(ls('*.IMA'));
%     end
%     cd(CurrentDir)
%     EPIFileDir = varargin{2};


% Create spm job files for preprocessing single subject's fMRI data

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% experiment-specific parameters
batchdir = 'L:\SPM12_batch';
atlas_path = 'L:\atlas\resliced_atlas\'; %%%%%%%%%%%%%%%%%%%%%%%%%
% spm_path = 'C:\Program Files\MATLAB\spm12';
spm_path = 'D:\work\spm12';
% spm_path = 'C:/toolbox/spm8/spm8';
% End of configuration section
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% addpath(spm_path); % comment to run in compiled spm8
spm('defaults', 'FMRI');
spm_jobman('initcfg');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%


crn = 1;

CurrentDir = pwd;
cd(varargin{1})
AnatFile = cellstr(ls('o*nii'));
if isempty(AnatFile{1})
    AnatFile = cellstr(ls('2*.nii'));
end
if isempty(AnatFile{1})
    AnatFile = cellstr(ls('su*.nii'));
end
if isempty(AnatFile{1})
    AnatFile = cellstr(ls('s*.nii'));
end

fno = AnatFile;
temp = strcat(varargin{1},'\',AnatFile{1},',1');
% AnatFile = cell(1,1);
AnatFile{1} = temp;
% AnatFile = cell(1,2);
% AnatFile{1} = T1FileDir;
% MeanFile = cellstr(ls('mean*nii'));
% MeanFile{1} = strcat(EPIFileDir,'/',MeanFile{1});
%%
clear matlabbatch
%%%%%%%%%%%%%%%%%
%%%    preprocess_job
%Dicom import
%%
matlabbatch{1}.spm.spatial.coreg.estwrite.ref = {'N:\Preterm_database\sub-CC00060XX03_ses-12501_T2w.nii,1'};
matlabbatch{1}.spm.spatial.coreg.estwrite.source = {[AnatFile{1} ',1']};
matlabbatch{1}.spm.spatial.coreg.estwrite.other = {''};
matlabbatch{1}.spm.spatial.coreg.estwrite.eoptions.cost_fun = 'nmi';
matlabbatch{1}.spm.spatial.coreg.estwrite.eoptions.sep = [6 3 1];
matlabbatch{1}.spm.spatial.coreg.estwrite.eoptions.tol = [0.02 0.02 0.02 0.001 0.001 0.001 0.01 0.01 0.01 0.001 0.001 0.001];
matlabbatch{1}.spm.spatial.coreg.estwrite.eoptions.fwhm = [4 4];
matlabbatch{1}.spm.spatial.coreg.estwrite.roptions.interp = 4;
matlabbatch{1}.spm.spatial.coreg.estwrite.roptions.wrap = [0 0 0];
matlabbatch{1}.spm.spatial.coreg.estwrite.roptions.mask = 0;
matlabbatch{1}.spm.spatial.coreg.estwrite.roptions.prefix = 'z';


%%%%%%%%%%
c = clock;

matfile = sprintf('%spreprocess_%d.mat', batchdir, c(1)*100000000 + c(2)*1000000 ...
                            + c(3)*10000 + c(4)*100 + c(5));
% save(matfile,'matlabbatch');
jobs = matfile;
spm_jobman('run',matlabbatch);
% spm_jobman('interactive',matlabbatch);
% cd(SMSFileDir)
% end

cd(CurrentDir)


end

