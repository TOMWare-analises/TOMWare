#include "YaraTOMWare.h"
int RunYara(std::string _rules_file, std::string _target_file, std::ofstream& OutFile, std::vector<std::string>& matched)
{
    // Load the YARA API dynamically to avoid windows.h / pin.h conflicts
    using namespace YaraAPI;

    // Convert the strings to wchar_t*
    const wchar_t* rules_file = ConvertToWideString(_rules_file);
    const wchar_t* target_file = ConvertToWideString(_target_file);

    // LoadLibrary and resolve YARA function pointers
    HMODULE hYaraLib = LoadLibrary(L"yaraCdef64.dll");
    if (hYaraLib == NULL) {
        std::cout << "Failed to load the YARA API." << std::endl;
        delete[] rules_file;
        delete[] target_file;
        return 1;
    }

    typedef int (*RunYaraFunc)(const wchar_t*, const wchar_t*, YARA_OUTPUT*);
    RunYaraFunc dynamic_run_yara = (RunYaraFunc)GetProcAddress(hYaraLib, "run_yara");
    if (dynamic_run_yara == NULL) {
        std::cout << "Failed to load run_yara from the YARA API." << std::endl;
        if (hYaraLib)
            FreeLibrary(hYaraLib);
        delete[] rules_file;
        delete[] target_file;
        return 1;
    }

    typedef void (*FreeYaraOutputFunc)(YARA_OUTPUT* output);
    FreeYaraOutputFunc dynamic_free_yara_output = (FreeYaraOutputFunc)GetProcAddress(hYaraLib, "free_yara_output");
    if (dynamic_free_yara_output == NULL) {
        std::cout << "Failed to load free_yara_output from the YARA API." << std::endl;
        if (hYaraLib)
            FreeLibrary(hYaraLib);
        delete[] rules_file;
        delete[] target_file;
        return 1;
    }

    YARA_OUTPUT output;
    int result = dynamic_run_yara(rules_file, target_file, &output);

    if (result == ERROR_SUCCESS)
    {
        OutFile << std::endl << "[+] YARA rules..." << std::endl;
        OutFile << "    Matches found: " << output.match_count << std::endl;
        OutFile << "    Matched rules: " << std::endl;

        // Iterate over rule matches
        RULE_MATCH* rule = output.rule_matches;
        while (rule)
        {
            std::string ruleid = rule->identifier;
            if (ruleid.find("Obsidium") != std::string::npos) {
                matched.push_back("Obsidium");
            }
            
            OutFile << "        " << rule->identifier << std::endl;
            STRING_MATCH* sm = rule->string_matches;
            OutFile << std::hex << std::uppercase;
            while (sm)
            {
                OutFile << "            String: " << sm->identifier << " at offset 0x" << sm->offset << std::endl;
                sm = sm->next;
            }
            OutFile << std::dec << std::nouppercase;
            rule = rule->next;
        }
        OutFile << "[*] Done" << std::endl << std::endl;

        // Free memory allocated by the API
        dynamic_free_yara_output(&output);
    }
    else
    {
        std::cerr << "YARA scan failed: " << result << std::endl;

        // Handle compiler errors
        ERROR_MESSAGE* error_msg = output.compiler_results.error_list;
        while (error_msg)
        {
            std::cerr << "Compiler error in file " << error_msg->file_name << " at line " << error_msg->line_number << L": " << error_msg->message << std::endl;
            error_msg = error_msg->next;
        }

        // Handle execution errors
        EXECUTION_ERROR* exec_error = output.execution_errors;
        while (exec_error)
        {
            std::cerr << "Execution error: " << exec_error->message << std::endl;
            exec_error = exec_error->next;
        }

        // Free memory allocated by the API
        dynamic_free_yara_output(&output);
    }

    if (hYaraLib)
        FreeLibrary(hYaraLib);

    // Free the wide-string memory
    delete[] rules_file;
    delete[] target_file;

    return 0;
}
