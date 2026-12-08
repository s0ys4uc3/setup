#!/usr/bin/env bash
MAC_OS_BANNER="SETUP INSTALLATION FOR MACOS"
LINUX_BANNER="SETUP INSTALLATION FOR LINUX"

OS_TYPE="$(uname -s)"
if [[ "${OS_TYPE}" == "Darwin" ]];
then
    echo ${MAC_OS_BANNER}
    xcode-select --install
    pip3 install -r ./requirements/requirements.txt -q
    git submodule update --init
    export PATH="$PATH:/opt/homebrew/bin:/Users/$(whoami)/Library/Python/3.9/bin"
    ansible-galaxy install -r ./requirements/requirements.yml 
    ansible-playbook setup.yml --ask-become-pass
elif [[ "${OS_TYPE}" == "Linux" ]];
then
    echo "${LINUX_BANNER}"
    git submodule update --init

    if command -v apt &> /dev/null; then
        echo "Rilevato apt (Debian/Ubuntu)"
        # comandi per apt
    elif command -v dnf &> /dev/null; then
        echo "Rilevato dnf (Fedora/RHEL)"
        if ! command -v pip3 &> /dev/null;
	then
		echo "pip3 non rilevato"
		sudo dnf install -y python3-pip -v
		VENV_DIR="$(mktemp -d)"
		trap 'rm -rf "${VENV_DIR}"' EXIT
		python3 -m venv "${VENV_DIR}"
		"${VENV_DIR}/bin/pip" install -r ./requirements/requirements.txt -q
		"${VENV_DIR}/bin/ansible-galaxy" install -r ./requirements/requirements.yml
		"${VENV_DIR}/bin/ansible-playbook" setup.yml --ask-become-pass

        else
                VENV_DIR="$(mktemp -d)"
                trap 'rm -rf "${VENV_DIR}"' EXIT
                python3 -m venv "${VENV_DIR}"
                "${VENV_DIR}/bin/pip" install -r ./requirements/requirements.txt -q
                "${VENV_DIR}/bin/ansible-galaxy" install -r ./requirements/requirements.yml
                "${VENV_DIR}/bin/ansible-playbook" setup.yml --ask-become-pass

	fi
    else
        echo "Altro package manager Linux"
    fi

fi

