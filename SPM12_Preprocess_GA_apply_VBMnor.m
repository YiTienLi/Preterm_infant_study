function SPM12_Preprocess_GA_apply_VBMnor(varargin)
% Input Format: SPM8_Preprocess_Full(T1FileDir,EPIFileDir)
% T1FileDir can be either the director to the T1 image file  or 
% the director to the folder which contains T1 image.
% addpath(genpath('/autofs/space/maki6_001/users/yitien/toolbox_yitien'))
global flowfield AnatFile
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
flowfield = cellstr(ls('u_r*.nii'));
temp = strcat(varargin{1},'\',flowfield{1});
flowfield{1} = temp;

Anat_File = cellstr(ls('DTI_MNI_*nii.gz'));
for ii = 1:4%length(Anat_File)
filetest = cellstr(ls(strrep(Anat_File{ii},'.gz','')));
if isempty(filetest{1})
    gunzip(Anat_File{ii});
    filetest = cellstr(ls(strrep(Anat_File{ii},'.gz','')));
end
% fno = AnatFile;
temp = strcat(varargin{1},'\',filetest{1});
% AnatFile = cell(1,1);
AnatFile{ii,1} = temp;
% AnatFile = cell(1,2);
% AnatFile{1} = T1FileDir;
% MeanFile = cellstr(ls('mean*nii'));
% MeanFile{1} = strcat(EPIFileDir,'/',MeanFile{1});
%
end
cd(varargin{1});
%%


clear matlabbatch
%%%%%%%%%%%%%%%%%
%%%    preprocess_job
%Dicom import
%%
for ii = 1:4%length(Anat_File)
matlabbatch{ii}.spm.tools.dartel.crt_warped.flowfields = flowfield;
matlabbatch{ii}.spm.tools.dartel.crt_warped.images = {{AnatFile{ii,1}}};
matlabbatch{ii}.spm.tools.dartel.crt_warped.jactransf = 0;
matlabbatch{ii}.spm.tools.dartel.crt_warped.K = 6;
matlabbatch{ii}.spm.tools.dartel.crt_warped.interp = 1;
end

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

% fnm = cellstr(ls(['c*' fno{1}]));
% for ii = 1:3
%     ma = MRIread(fnm{ii});
%     if ii == 1
%         mask = ma.vol;
%     else
%         mask = mask + ma.vol;
%     end
% end
% fn = cellstr(ls(['m' fno{1}]));
% T1 = MRIread(fn{1});
% MRIwrite(T1,'mT1.nii');
% T1.vol = T1.vol.*mask;
% MRIwrite(T1,'mT1_BET.nii');
% delTarget = {'a*'};
%          
% for d = 1:length(delTarget)
%     DelFile = cellstr(ls(delTarget{d}));
%     if(length(DelFile)==1)
%        continue
%     else
%        for df = 1:length(DelFile)
%            delete(DelFile{df})
%        end
%    end
% end
% 
%    dat = cellstr(ls('rp*txt'));   
%     A=importdata(dat{1});
%     if max(max(A))>=3 || min(min(A))<=-3
%         fprintf('Subj movement exceed the limit!!! Plz Check!!!!\n')
%         fprintf('Subj movement exceed the limit!!! Plz Check!!!!\n')
%         fprintf('Subj movement exceed the limit!!! Plz Check!!!!\n')
%     end
cd(CurrentDir)


end

