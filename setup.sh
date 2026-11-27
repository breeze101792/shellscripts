#!/usr/bin/env bash
# Get Script Path
HS_SCRIPT_PATH=""
HS_ENV_SHELL=""
if [ "$(echo $0 | sed 's/^-//g')" = "zsh" ]
then
    HS_ENV_SHELL="zsh"
    if [ -f "$(dirname ${0})/source.sh" ]
    then
        # zsh
        HS_SCRIPT_PATH="$(dirname ${0})"
    fi
elif [ "$(echo $0 | sed 's/^-//g')" = "bash" ]
then
    HS_ENV_SHELL="bash"
    if [ -n "${BASH_SOURCE}" ] && [ -f "$(dirname ${BASH_SOURCE[0]})/source.sh" ]
    then
        # bash
        HS_SCRIPT_PATH="$(dirname ${BASH_SOURCE[0]})"
    fi
elif [ "$(echo $0 | sed 's/^-//g')" = "sh" ]
then
    HS_ENV_SHELL="sh"
else
    # fall back settings
    if [ "$(echo $SHELL | sed 's|/.*/||g')" = "zsh" ]
    then
        HS_ENV_SHELL="zsh"
        if [ -f "$(dirname ${0})/source.sh" ]
        then
            # zsh
            HS_SCRIPT_PATH="$(dirname ${0})"
        fi
    elif [ "$(echo $SHELL | sed 's|/.*/||g')" = "bash" ]
    then
        HS_ENV_SHELL="bash"
        if [ -n "${BASH_SOURCE}" ] && [ -f "$(dirname ${BASH_SOURCE[0]})/source.sh" ]
        then
            # bash
            HS_SCRIPT_PATH="$(dirname ${BASH_SOURCE[0]})"
        fi
    elif [ "$(echo $SHELL | sed 's|/.*/||g')" = "sh" ]
    then
        HS_ENV_SHELL="sh"
    else
        # defaut use bash
        HS_ENV_SHELL="bash"
        if [ -n "${BASH_SOURCE}" ] && [ -f "$(dirname ${BASH_SOURCE[0]})/source.sh" ]
        then
            # bash
            HS_SCRIPT_PATH="$(dirname ${BASH_SOURCE[0]})"
        fi
    fi
fi
HS_SCRIPT_PATH=$(realpath ${HS_SCRIPT_PATH})

function setup_shell()
{
    local rc_script=''
    # Mac dosen't have timeout
    if ! command -v timeout > /dev/null
    then
        echo "timeout not found on your shell. you mean need to install coreutils on Mac"
        exit -1
    fi

    if [ "${HS_ENV_SHELL}" = "bash" ]
    then
        rc_script=~/.bashrc
    elif [ "${HS_ENV_SHELL}" = "zsh" ]
    then
        rc_script=~/.zshrc
    else
        echo 'Shell not supported.'
        return -1
    fi
    touch ${rc_script}
    if ! cat ${rc_script} | grep 'source\.sh'
    then
        echo source ${HS_SCRIPT_PATH}/source.sh -s=${HS_ENV_SHELL}
        echo source ${HS_SCRIPT_PATH}/source.sh -s=${HS_ENV_SHELL} >> ${rc_script}
    else
        echo 'HS Already install'
    fi
}
setup_work()
{
    local templ_work="${HS_SCRIPT_PATH}/tools/template/template_work.sh"
    if test -z ${HS_PATH_WORK}; then
        echo "Work path not found. Work:'${HS_PATH_WORK}'"
        return -1
    fi

    if ! test -d ${HS_PATH_WORK}
    then
        mkdir -p ${HS_PATH_WORK}
    fi

    if ! test -f ${HS_PATH_WORK}/work.sh
    then
        cp ${templ_work} ${HS_PATH_WORK}/work.sh
    fi

    if ! test -f ${HS_PATH_WORK}/hslwork.sh
    then
        echo "# HSL WORK Script." > ${HS_PATH_WORK}/hslwork.sh
    fi
    echo "Work Setup finished."
}
function setup_shell_lite()
{
    local rc_script=''
    if [ "${HS_ENV_SHELL}" = "bash" ]
    then
        rc_script=~/.bashrc
    else
        echo 'Shell not supported.'
        return -1
    fi
    cp -f ${HS_SCRIPT_PATH}/tools/hslite/hslite.sh ${HOME}/hslite.sh
    touch ${rc_script}
    if ! $(cat ${rc_script} | grep 'source\.sh')
    then
        echo source ${HOME}/hslite.sh
        echo source ${HOME}/hslite.sh >> ${rc_script}
    else
        echo 'HS Already install'
    fi
}
function setup_inputrc()
{
    local rc_script="${HOME}/.inputrc"
    if test -e "${rc_script}"
    then
        echo "${rc_script} already exist."
    else
        echo "link ${rc_script}"
        ln -s "${HS_SCRIPT_PATH}/configs/home/inputrc" "${rc_script}"
    fi
}
function setup_tmux()
{
    if ! command -v bc > /dev/null
    then
        echo "bc not found on your shell"
        exit -1
    fi
    if ! test -e "${HOME}/.tmux.conf"; then
        ln -sf ${HS_SCRIPT_PATH}/configs/tmux/tmux.conf ${HOME}/.tmux.conf
    else
        echo ".tmux.config exist, skip copy."
    fi
    if ! test -e "${HOME}/.screenrc"; then
        ln -sf ${HS_SCRIPT_PATH}/configs/home/screenrc ${HOME}/.screenrc
    else
        echo ".screenrc exist, skip copy."
    fi
}
function setup_git()
{
    local var_config_path=${HOME}/.config/git
    local var_def_cfg=${HOME}/.gitconfig
    # local backup_path=${HS_SCRIPT_PATH}/backup/git_bak_`tstamp`

    if [ ! -f "${HOME}/.gitconfig" ] || ! cat "${HOME}/.gitconfig" | grep 'config/git/config.cfg' > /dev/null
    then
        # echo "${HOME}/.gitconfig exist."
        # echo "Please remove before using this script"
        # return
        touch ${var_def_cfg}
        if ! cat "${HOME}/.gitconfig" | grep '\[include\]' > /dev/null
        then
            echo [include] >> ${var_def_cfg}
            echo "    path = ${HOME}/.config/git/config.cfg" >> ${var_def_cfg}
        else
            echo sed -i "/\[include\]/a \ \ \ \ path = ${HOME}/.config/git/config.cfg" ${var_def_cfg}
            sed -i "/\[include\]/a \ \ \ \ path = ${HOME}/.config/git/config.cfg" ${var_def_cfg}
        fi
    else
        echo "${var_def_cfg} exist"
    fi

    if [ ! -d "${var_config_path}" ]
    then
        mkdir -p ${var_config_path}
    fi
    ln -sf ${HS_SCRIPT_PATH}/configs/git/*   ${var_config_path}/
    if [ ! -f "${var_config_path}/git-credentials" ]
    then
        cp ${HS_SCRIPT_PATH}/configs/git/template/credentials_template.cfg ${var_config_path}/git-credentials
    else
        echo "${var_config_path}/credential.cfg exist"
    fi

    if [ ! -f "${var_config_path}/feature.cfg" ]
    then
        cp ${HS_SCRIPT_PATH}/configs/git/template/feature_template.cfg ${var_config_path}/feature.cfg
    else
        echo "${var_config_path}/feature.cfg exist"
    fi

    touch ${var_config_path}/work.cfg

    if [ ! -f "${var_config_path}/user.cfg" ]
    then
        echo "Enter User Name:"
        read var_user_name
        echo "Enter User Mail:"
        read var_user_mail
        echo "[user]" >> ${var_config_path}/user.cfg
        echo "    email = ${var_user_mail}" >> ${var_config_path}/user.cfg
        echo "    name = ${var_user_name}" >> ${var_config_path}/user.cfg
    fi
    cat ${var_def_cfg}

    ## Others
    ##################################################################
    # git config --global http.sslVerify false

}
function setup_usr()
{
    echo "Setup Local usr"
    local local_usr_path=${HOME}/.usr
    mkdir ${local_usr_path}
    mkdir ${local_usr_path}/bin
    mkdir ${local_usr_path}/lib

}
function setup_config()
{
    echo "Setup Local config"
    local local_config_path=${HOME}/.hsconfig.sh

    echo "########################################################" >> ${local_config_path}
    echo "#####                                              #####" >> ${local_config_path}
    echo "#####    Template Setting                          #####" >> ${local_config_path}
    echo "#####                                              #####" >> ${local_config_path}
    echo "########################################################" >> ${local_config_path}

    echo "########################################################" >> ${local_config_path}
    echo "#####    Config Setting Zone                       #####" >> ${local_config_path}
    echo "########################################################" >> ${local_config_path}
    cat ${HS_SCRIPT_PATH}/shell/enviroment/config.sh | grep test |grep HS_CONFIG | sed "s/^.*&/#/g" >> ${local_config_path}
    echo "########################################################" >> ${local_config_path}
    echo "#####    Path Setting Zone                         #####" >> ${local_config_path}
    echo "########################################################" >> ${local_config_path}
    cat ${HS_SCRIPT_PATH}/shell/enviroment/config.sh | grep test |grep HS_PATH | grep -v "ECD" | sed "s/^.*&/#/g" >> ${local_config_path}
    echo "########################################################" >> ${local_config_path}
    echo "#####    Platform Setting Zone                     #####" >> ${local_config_path}
    echo "########################################################" >> ${local_config_path}
    cat ${HS_SCRIPT_PATH}/shell/enviroment/config.sh | grep test |grep HS_PLATFORM | sed "s/^.*&/#/g" >> ${local_config_path}
    echo "########################################################" >> ${local_config_path}
    echo "#####    VARs Zone                                 #####" >> ${local_config_path}
    echo "########################################################" >> ${local_config_path}
    cat ${HS_SCRIPT_PATH}/shell/enviroment/config.sh | grep test |grep HS_VAR | grep -v "ECD" | sed "s/^.*&/#/g" >> ${local_config_path}
    echo "########################################################" >> ${local_config_path}
    echo "#####    Shortcut Path                             #####" >> ${local_config_path}
    echo "########################################################" >> ${local_config_path}
    cat ${HS_SCRIPT_PATH}/shell/enviroment/config.sh | grep test | grep "ECD" | sed "s/^.*&/#/g" >> ${local_config_path}

    cat ${local_config_path}
}
function setup_hsexc()
{
    local var_hs_target_path="$(realpath ~/.usr/bin)/hsexc"
    echo "${SHELL} ${HS_SCRIPT_PATH}/source.sh --silence=n -p ${HS_SCRIPT_PATH} -x "'$@' > ${var_hs_target_path}
    chmod u+x ${var_hs_target_path}
}
function excute()
{
    echo "Script Path:${HS_SCRIPT_PATH}"
    echo ${SHELL} ${HS_SCRIPT_PATH}/source.sh --silence=n -p ${HS_SCRIPT_PATH} -x $@
    ${SHELL} ${HS_SCRIPT_PATH}/source.sh --silence=n -p ${HS_SCRIPT_PATH} -x $@
}
function setup()
{
    while [ "$#" != "0" ]
    do
        case $1 in
            -w|--work)
                setup_work
                ;;
            -t|--tmux)
                setup_tmux
                ;;
            -i|--inputrc)
                setup_inputrc
                ;;
            -g|--git)
                setup_git
                ;;
            -hs|--shell-setup)
                setup_shell
                ;;
            -s|--setup)
                setup_shell
                setup_work
                setup_config
                setup_inputrc
                setup_usr
                setup_tmux
                setup_git
                ;;
            -l|--lite)
                setup_shell_lite
                ;;
            -u|--usr)
                setup_usr
                ;;
            -c|--config)
                setup_config
                ;;
            -hx|--hs-excute)
                setup_hsexc
                ;;
            -x|--excute)
                shift 1
                excute $@
                return 0
                ;;
            -h|--help)
                echo "Setup Usage"
                printf "    %- 32s\n            %s\n" "-i|--inputrc" "Configure .inputrc for better command-line editing."
                printf "    %- 32s\n            %s\n" "-t|--tmux" "Configure tmux settings."
                printf "    %- 32s\n            %s\n" "-g|--git" "Configure global Git settings and user details."
                printf "    %- 32s\n            %s\n" "-s|--setup" "Configure all settings (shell, inputrc, tmux, git)."
                printf "    %- 32s\n            %s\n" "-hs|--shell-setup" "Configure the shell environment by adding necessary source scripts to .bashrc or .zshrc."
                printf "    %- 32s\n            %s\n" "-l|--lite" "Configure a lightweight shell setup."
                printf "    %- 32s\n            %s\n" "-c|--config" "Generate a local configuration file with various settings."
                printf "    %- 32s\n            %s\n" "-u|--usr" "Create a local user directory structure (/.usr/bin, /.usr/lib)."
                printf "    %- 32s\n            %s\n" "-hs|--hs-excute" "Create hs excutable on .usr/bin"
                printf "    %- 32s\n            %s\n" "-x|--excute" "Execute commands within the configured environment."
                printf "    %- 32s\n            %s\n" "-h|--help" "Show this help message."
                return 0
                ;;
            *)
                echo "Unknow args: $@"
                exit 1
                ;;
        esac
        shift 1
    done
}
setup $@
