#include "Chat.h"
#include "CommandScript.h"
#include "DatabaseEnv.h"
#include "Player.h"
#include "ScriptMgr.h"
#include "WorldSession.h"
#include <ctime>
#include <cstdio>
#include <string>
#include <unordered_map>

using namespace Acore::ChatCommands;

static std::unordered_map<uint32, uint32> s_gmqpOffset;

class gmquickpad_sync_commandscript : public CommandScript
{
public:
    gmquickpad_sync_commandscript() : CommandScript("gmquickpad_sync_commandscript") { }

    ChatCommandTable GetCommands() const override
    {
        static ChatCommandTable gmqpSubTable =
        {
            { "sync", HandleGMQPSyncCommand, SEC_MODERATOR, Console::No },
            { "next", HandleGMQPNextCommand, SEC_MODERATOR, Console::No }
        };
        static ChatCommandTable commandTable =
        {
            { "gmqp", gmqpSubTable }
        };
        return commandTable;
    }

    static bool SendPage(ChatHandler* handler, uint32 acctId, uint32 offset)
    {
        if (offset == 0)
        {
            std::time_t t = std::time(nullptr);
            std::tm* lt = std::localtime(&t);
            int hr = lt->tm_hour % 12;
            if (hr == 0) hr = 12;
            const char* ap = (lt->tm_hour >= 12) ? "PM" : "AM";
            char stamp[64];
            std::snprintf(stamp, sizeof(stamp), "%d/%d/%02d %d:%02d:%02d %s",
                lt->tm_mon + 1, lt->tm_mday, lt->tm_year % 100, hr, lt->tm_min, lt->tm_sec, ap);
            handler->PSendSysMessage("[GMQP_START] {}", stamp);
        }

        const uint32 pageSize = 560;
        std::string charUnion;
        std::string banUnion;
        int rlmIdx = 1;
        if (QueryResult dbs = LoginDatabase.Query("SHOW DATABASES LIKE 'acore_characters%'"))
        {
            do
            {
                std::string dbn = dbs->Fetch()[0].Get<std::string>();
                if (!charUnion.empty()) { charUnion += " UNION ALL "; banUnion += " UNION ALL "; }
                charUnion += "(SELECT guid, account, name, " + std::to_string(rlmIdx) + " AS rlm FROM `" + dbn + "`.characters)";
                banUnion += "(SELECT guid, " + std::to_string(rlmIdx) + " AS rlm FROM `" + dbn + "`.character_banned WHERE active = 1)";
                ++rlmIdx;
            } while (dbs->NextRow());
        }
        if (charUnion.empty())
        {
            charUnion = "(SELECT guid, account, name, 1 AS rlm FROM acore_characters.characters)";
            banUnion = "(SELECT guid, 1 AS rlm FROM acore_characters.character_banned WHERE active = 1)";
        }

        QueryResult res = LoginDatabase.Query(
            "SELECT a.username, COALESCE(c.name, ''), "
            "IF(MAX(ab.id) IS NOT NULL, 1, 0), "
            "IF(MAX(cb.guid) IS NOT NULL, 1, 0) "
            "FROM acore_auth.account a "
            "LEFT JOIN (" + charUnion + ") c ON c.account = a.id "
            "LEFT JOIN acore_auth.account_banned ab ON ab.id = a.id AND ab.active = 1 "
            "LEFT JOIN (" + banUnion + ") cb ON cb.guid = c.guid AND cb.rlm = c.rlm "
            "WHERE UPPER(a.username) NOT REGEXP '^(RNDBOT|ADDCLASS)' AND UPPER(a.username) <> 'AC_MAINT_SOAP' "
            "GROUP BY a.id, a.username, c.rlm, c.guid, c.name "
            "ORDER BY a.username ASC, c.name ASC "
            "LIMIT " + std::to_string(pageSize) + " OFFSET " + std::to_string(offset)
        );

                uint32 fetched = 0;
        if (res)
        {
            std::string batch;
            int count = 0;
            do
            {
                Field* f = res->Fetch();
                if (!batch.empty())
                    batch += ';';
                batch += f[0].Get<std::string>() + "|" + f[1].Get<std::string>() + "|" +
                         std::to_string(f[2].Get<uint32>()) + "|" + std::to_string(f[3].Get<uint32>());
                ++count;
                ++fetched;
                if (count >= 7)
                {
                    handler->PSendSysMessage("[GMQP_ROW] {}", batch);
                    batch.clear();
                    count = 0;
                }
            } while (res->NextRow());

            if (!batch.empty())
                handler->PSendSysMessage("[GMQP_ROW] {}", batch);
        }

        if (fetched >= pageSize)
        {
            s_gmqpOffset[acctId] = offset + fetched;
            handler->SendSysMessage("[GMQP_MORE]");
        }
        else
        {
            s_gmqpOffset.erase(acctId);
            handler->SendSysMessage("[GMQP_END]");
        }

        return true;
    }

    static bool HandleGMQPSyncCommand(ChatHandler* handler)
    {
        uint32 acctId = handler->GetSession() ? handler->GetSession()->GetAccountId() : 0;
        return SendPage(handler, acctId, 0);
    }

    static bool HandleGMQPNextCommand(ChatHandler* handler)
    {
        uint32 acctId = handler->GetSession() ? handler->GetSession()->GetAccountId() : 0;
        uint32 offset = s_gmqpOffset[acctId];
        return SendPage(handler, acctId, offset);
    }
};

void AddSC_mod_gmquickpad_sync()
{
    new gmquickpad_sync_commandscript();
}

void Addmod_gmquickpad_syncScripts()
{
    AddSC_mod_gmquickpad_sync();
}
