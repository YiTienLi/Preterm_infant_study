function SPM12_Preprocess_GA_DARTEL(varargin)
% Input Format: SPM8_Preprocess_Full(T1FileDir,EPIFileDir)
% T1FileDir can be either the director to the T1 image file  or 
% the director to the folder which contains T1 image.
% addpath(genpath('/autofs/space/maki6_001/users/yitien/toolbox_yitien'))
% addpath('/autofs/space/maki6_001/users/r04945014/toolbox_server')

CurrentDir = pwd;
cd(varargin{1})
rc1File = cellstr(ls('rc1*.nii'));
rc2File = cellstr(ls('rc2*.nii'));
rc3File = cellstr(ls('rc3*.nii'));
% rc4File = cellstr(ls('rc4*.nii'));
% rc5File = cellstr(ls('rc5*.nii'));

fn = rc1File{1}(4:end);
fnT1 = cellstr(ls(['m' fn]));
T1 = MRIread(fnT1{1});
MRIwrite(T1,'mT1.nii');

fnc1 = cellstr(ls(['c1' fn]));
c1 = MRIread(fnc1{1});
MRIwrite(c1,'mGM.nii');

fnc2 = cellstr(ls(['c2' fn]));
c2 = MRIread(fnc2{1});
MRIwrite(c2,'mWM.nii');

fnc3 = cellstr(ls(['c3' fn]));
c3 = MRIread(fnc3{1});
MRIwrite(c3,'mCSF.nii');

mask = c1.vol+c2.vol+c3.vol;
T1.vol = T1.vol.*mask;
MRIwrite(T1,'mT1_BET.nii');

fnT1 = cellstr(ls('mT1.nii'));
fnT1bet = cellstr(ls('mT1_BET.nii'));

% fnc4 = cellstr(ls(['c4' fn]));
% fnc5 = cellstr(ls(['c5' fn]));

rc1FileDir = strcat(varargin{1},'/',rc1File{1});
rc2FileDir = strcat(varargin{1},'/',rc2File{1});
rc3FileDir = strcat(varargin{1},'/',rc3File{1});
% rc4FileDir = strcat(varargin{1},'/',rc4File{1});
% rc5FileDir = strcat(varargin{1},'/',rc5File{1});

fnc1FileDir = strcat(varargin{1},'/',fnc1{1});
fnc2FileDir = strcat(varargin{1},'/',fnc2{1});
fnc3FileDir = strcat(varargin{1},'/',fnc3{1});
% fnc4FileDir = strcat(varargin{1},'/',fnc4{1});
% fnc5FileDir = strcat(varargin{1},'/',fnc5{1});

fnT1betFileDir = strcat(varargin{1},'/',fnT1{1});
fnT1FileDir = strcat(varargin{1},'/',fnT1bet{1});
cd(CurrentDir)

% EPIFileDir = varargin{2};


% Create spm job files for preprocessing single subject's fMRI data

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% experiment-specific parameters
batchdir = 'D:\SPM12_batch\';
% atlas_path = 'N:\Preterm_database\BrainAge\'; %%%%%%%%%%%%%%%%%%%%%%%%%
atlas_path = 'N:\Preterm_database\BrainAge\DHCP_Term\sub-CC00060XX03\T2\';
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

tissueFile = cell(3,1);
tissueFile{1} = {rc1FileDir};
tissueFile{2} = {rc2FileDir};
tissueFile{3} = {rc3FileDir};
% tissueFile{4} = {fnc4FileDir};
% tissueFile{5} = {fnc5FileDir};

raw_tissueFile = cell(3,1);
raw_tissueFile{1} = fnc1FileDir;
raw_tissueFile{2} = fnc2FileDir;
raw_tissueFile{3} = fnc3FileDir;
% raw_tissueFile{4} = fnc4FileDir;
% raw_tissueFile{5} = fnc5FileDir;

cd(varargin{1})



clear matlabbatch
%%%%%%%%%%%%%%%%%
%%%    preprocess_job
% matlabbatch{1}.spm.tools.dartel.warp.images = tissueFile;
% matlabbatch{1}.spm.tools.dartel.warp.settings.template = 'Template';
% matlabbatch{1}.spm.tools.dartel.warp.settings.rform = 0;
% matlabbatch{1}.spm.tools.dartel.warp.settings.param(1).its = 3;
% matlabbatch{1}.spm.tools.dartel.warp.settings.param(1).rparam = [4 2 1e-06];
% matlabbatch{1}.spm.tools.dartel.warp.settings.param(1).K = 0;
% matlabbatch{1}.spm.tools.dartel.warp.settings.param(1).slam = 16;
% matlabbatch{1}.spm.tools.dartel.warp.settings.param(2).its = 3;
% matlabbatch{1}.spm.tools.dartel.warp.settings.param(2).rparam = [2 1 1e-06];
% matlabbatch{1}.spm.tools.dartel.warp.settings.param(2).K = 0;
% matlabbatch{1}.spm.tools.dartel.warp.settings.param(2).slam = 8;
% matlabbatch{1}.spm.tools.dartel.warp.settings.param(3).its = 3;
% matlabbatch{1}.spm.tools.dartel.warp.settings.param(3).rparam = [1 0.5 1e-06];
% matlabbatch{1}.spm.tools.dartel.warp.settings.param(3).K = 1;
% matlabbatch{1}.spm.tools.dartel.warp.settings.param(3).slam = 4;
% matlabbatch{1}.spm.tools.dartel.warp.settings.param(4).its = 3;
% matlabbatch{1}.spm.tools.dartel.warp.settings.param(4).rparam = [0.5 0.25 1e-06];
% matlabbatch{1}.spm.tools.dartel.warp.settings.param(4).K = 2;
% matlabbatch{1}.spm.tools.dartel.warp.settings.param(4).slam = 2;
% matlabbatch{1}.spm.tools.dartel.warp.settings.param(5).its = 3;
% matlabbatch{1}.spm.tools.dartel.warp.settings.param(5).rparam = [0.25 0.125 1e-06];
% matlabbatch{1}.spm.tools.dartel.warp.settings.param(5).K = 4;
% matlabbatch{1}.spm.tools.dartel.warp.settings.param(5).slam = 1;
% matlabbatch{1}.spm.tools.dartel.warp.settings.param(6).its = 3;
% matlabbatch{1}.spm.tools.dartel.warp.settings.param(6).rparam = [0.25 0.125 1e-06];
% matlabbatch{1}.spm.tools.dartel.warp.settings.param(6).K = 6;
% matlabbatch{1}.spm.tools.dartel.warp.settings.param(6).slam = 0.5;
% matlabbatch{1}.spm.tools.dartel.warp.settings.optim.lmreg = 0.01;
% matlabbatch{1}.spm.tools.dartel.warp.settings.optim.cyc = 3;
% matlabbatch{1}.spm.tools.dartel.warp.settings.optim.its = 3;

% matlabbatch{end+1}.spm.tools.dartel.mni_norm.template(1) = cfg_dep('Run Dartel (create Templates): Template (Iteration 6)', substruct('.','val', '{}',{1}, '.','val', '{}',{1}, '.','val', '{}',{1}, '.','val', '{}',{1}), substruct('.','template', '()',{7}));
% matlabbatch{end}.spm.tools.dartel.mni_norm.data.subj.flowfield(1) = cfg_dep('Run Dartel (create Templates): Flow Fields', substruct('.','val', '{}',{1}, '.','val', '{}',{1}, '.','val', '{}',{1}, '.','val', '{}',{1}), substruct('.','files', '()',{':'}));
% matlabbatch{end}.spm.tools.dartel.mni_norm.data.subj.images = raw_tissueFile;

matlabbatch{1}.spm.tools.dartel.warp1.images = tissueFile;
matlabbatch{1}.spm.tools.dartel.warp1.settings.rform = 0;
matlabbatch{1}.spm.tools.dartel.warp1.settings.param(1).its = 3;
matlabbatch{1}.spm.tools.dartel.warp1.settings.param(1).rparam = [4 2 1e-06];
matlabbatch{1}.spm.tools.dartel.warp1.settings.param(1).K = 0;
matlabbatch{1}.spm.tools.dartel.warp1.settings.param(1).template = {[atlas_path '\Template_6.nii']};
matlabbatch{1}.spm.tools.dartel.warp1.settings.param(2).its = 3;
matlabbatch{1}.spm.tools.dartel.warp1.settings.param(2).rparam = [2 1 1e-06];
matlabbatch{1}.spm.tools.dartel.warp1.settings.param(2).K = 0;
matlabbatch{1}.spm.tools.dartel.warp1.settings.param(2).template = {[atlas_path '\Template_6.nii']};
matlabbatch{1}.spm.tools.dartel.warp1.settings.param(3).its = 3;
matlabbatch{1}.spm.tools.dartel.warp1.settings.param(3).rparam = [1 0.5 1e-06];
matlabbatch{1}.spm.tools.dartel.warp1.settings.param(3).K = 1;
matlabbatch{1}.spm.tools.dartel.warp1.settings.param(3).template = {[atlas_path '\Template_6.nii']};
matlabbatch{1}.spm.tools.dartel.warp1.settings.param(4).its = 3;
matlabbatch{1}.spm.tools.dartel.warp1.settings.param(4).rparam = [0.5 0.25 1e-06];
matlabbatch{1}.spm.tools.dartel.warp1.settings.param(4).K = 2;
matlabbatch{1}.spm.tools.dartel.warp1.settings.param(4).template = {[atlas_path '\Template_6.nii']};
matlabbatch{1}.spm.tools.dartel.warp1.settings.param(5).its = 3;
matlabbatch{1}.spm.tools.dartel.warp1.settings.param(5).rparam = [0.25 0.125 1e-06];
matlabbatch{1}.spm.tools.dartel.warp1.settings.param(5).K = 4;
matlabbatch{1}.spm.tools.dartel.warp1.settings.param(5).template = {[atlas_path '\Template_6.nii']};
matlabbatch{1}.spm.tools.dartel.warp1.settings.param(6).its = 3;
matlabbatch{1}.spm.tools.dartel.warp1.settings.param(6).rparam = [0.25 0.125 1e-06];
matlabbatch{1}.spm.tools.dartel.warp1.settings.param(6).K = 6;
matlabbatch{1}.spm.tools.dartel.warp1.settings.param(6).template = {[atlas_path '\Template_6.nii']};
matlabbatch{1}.spm.tools.dartel.warp1.settings.optim.lmreg = 0.01;
matlabbatch{1}.spm.tools.dartel.warp1.settings.optim.cyc = 3;
matlabbatch{1}.spm.tools.dartel.warp1.settings.optim.its = 3;

matlabbatch{end+1}.spm.tools.dartel.mni_norm.template = {[atlas_path '\Template_6.nii']};
matlabbatch{end}.spm.tools.dartel.mni_norm.data.subj.flowfield(1) = cfg_dep('Run Dartel (existing Templates): Flow Fields', substruct('.','val', '{}',{1}, '.','val', '{}',{1}, '.','val', '{}',{1}, '.','val', '{}',{1}), substruct('.','files', '()',{':'}));
matlabbatch{end}.spm.tools.dartel.mni_norm.data.subj.images = raw_tissueFile;

matlabbatch{end}.spm.tools.dartel.mni_norm.vox = [1.5 1.5 1.5];
matlabbatch{end}.spm.tools.dartel.mni_norm.bb = [-90 -126 -72
                                                90 90 108];
matlabbatch{end}.spm.tools.dartel.mni_norm.preserve = 1;
matlabbatch{end}.spm.tools.dartel.mni_norm.fwhm = [2 2 2];

matlabbatch{end+1}.spm.tools.dartel.mni_norm.template = {[atlas_path '\Template_6.nii']};
matlabbatch{end}.spm.tools.dartel.mni_norm.data.subj.flowfield(1) = cfg_dep('Run Dartel (existing Templates): Flow Fields', substruct('.','val', '{}',{1}, '.','val', '{}',{1}, '.','val', '{}',{1}, '.','val', '{}',{1}), substruct('.','files', '()',{':'}));
matlabbatch{end}.spm.tools.dartel.mni_norm.data.subj.images = {fnT1betFileDir;fnT1FileDir};

matlabbatch{end}.spm.tools.dartel.mni_norm.vox = [1.5 1.5 1.5];
matlabbatch{end}.spm.tools.dartel.mni_norm.bb = [-90 -126 -72
                                                90 90 108];
matlabbatch{end}.spm.tools.dartel.mni_norm.preserve = 0;
matlabbatch{end}.spm.tools.dartel.mni_norm.fwhm = [0 0 0];
%%%%%%%%%%
c = clock;

matfile = sprintf('%spreprocess_%d.mat', batchdir, c(1)*100000000 + c(2)*1000000 ...
                            + c(3)*10000 + c(4)*100 + c(5));
% save(matfile,'matlabbatch');
jobs = matfile;
spm_jobman('run',matlabbatch);
% spm_jobman('interactive',matlabbatch);
% cd(SMSFileDir)

% fnT1 = cellstr(ls('wmT1_BET.nii'));
% T1 = MRIread(fnT1{1});
fntemp = cellstr(ls('smwc1*.nii'));
temp = MRIread(fntemp{1});
MRIwrite(temp,'smwmGM.nii');
fntemp = cellstr(ls('smwc2*.nii'));
temp = MRIread(fntemp{1});
MRIwrite(temp,'smwmWM.nii');
fntemp = cellstr(ls('smwc3*.nii'));
temp = MRIread(fntemp{1});
MRIwrite(temp,'smwmCSF.nii');

cd(CurrentDir)


end

