// Puts the machine code of each asm fn from proved programs into a draft: over the fn's compiled body, or, where that is too short, over
// another such body that is dead now, with a jump to it. An asm fn runs from any address, so its bytes are copied as they are.
// usage: asmin DRAFT DRAFT.SYMS (PROVED PROVED.SYMS).., where SYMS is what nm -S prints. Changes DRAFT; exits 1 if one had no room.
#include <algorithm>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <map>
#include <string>
#include <vector>
using namespace std;
using u64 = uint64_t;
struct Sym { u64 at, size; string name; };
struct Put { Sym from, to; int program; };

[[noreturn]] void die(const string &why) { fprintf(stderr, "asmin: %s\n", why.c_str()); exit(2); }
FILE *opened(const char *path, const char *how) { FILE *f = fopen(path, how); if (!f) { perror(path); exit(2); } return f; }

vector<Sym> syms(const char *path) {
    vector<Sym> v; FILE *f = opened(path, "r"); static char line[65536], name[65536]; char kind; unsigned long at, size;
    while (fgets(line, sizeof line, f)) if (sscanf(line, "%lx %lx %c %65535s", &at, &size, &kind, name) == 4 && (kind == 'T' || kind == 't')) v.push_back({at, size, name});
    fclose(f); if (v.empty()) die(string(path) + " names no fn"); return v;
}

vector<uint8_t> bytes(const char *path) {
    FILE *f = opened(path, "rb"); fseek(f, 0, SEEK_END); vector<uint8_t> b(ftell(f)); rewind(f);
    if (fread(b.data(), 1, b.size(), f) != b.size()) die(string("can't read ") + path);
    fclose(f); return b;
}

int main(int argc, char **argv) {
    if (argc < 5 || argc % 2 == 0) die("usage: asmin DRAFT DRAFT.SYMS (PROVED PROVED.SYMS)..");
    auto draft = bytes(argv[1]); map<string, Sym> in_draft; for (auto &s : syms(argv[2])) in_draft[s.name] = s;
    const string tail = "::asm-code"; vector<Put> puts; vector<vector<uint8_t>> proved; map<string, int> have;
    for (int k = 3; k + 1 < argc; k += 2) {
        proved.push_back(bytes(argv[k]));
        for (auto &s : syms(argv[k + 1])) {
            if (s.name.size() <= tail.size() || s.name.compare(s.name.size() - tail.size(), tail.size(), tail)) continue;
            string body = s.name.substr(0, s.name.size() - tail.size()); auto to = in_draft.find(body);
            if (to != in_draft.end() && !have[body]++) puts.push_back({s, to->second, (int)proved.size() - 1});
        }
    }
    // An address is taken for the place in the file, as Rattle's linker lays it out: anything else would patch the wrong bytes.
    for (auto &p : puts) if (p.from.at + p.from.size > proved[p.program].size() || p.to.at + p.to.size > draft.size()) die(p.to.name + " lies past the end of its file");
    vector<pair<u64, u64>> rooms; for (auto &p : puts) if (p.to.size > 64) rooms.push_back({(p.to.at + 8 + 15) & ~15ull, p.to.at + p.to.size});
    sort(puts.begin(), puts.end(), [](const Put &a, const Put &b) { return a.from.size > b.from.size; });
    int missed = 0;
    for (auto &p : puts) {
        bool done = false;
        for (auto &r : rooms) {
            u64 at = (r.first + 31) & ~31ull; if (at + p.from.size > r.second) at = r.first;
            if (at + p.from.size > r.second) continue;
            printf("put %lx %lu %s\n", (unsigned long)at, (unsigned long)p.from.size, p.from.name.c_str());
            memcpy(&draft[at], &proved[p.program][p.from.at], p.from.size);
            int32_t jump = (int32_t)(at - (p.to.at + 5)); draft[p.to.at] = 0xE9; memcpy(&draft[p.to.at + 1], &jump, 4);
            r.first = (at + p.from.size + 15) & ~15ull; done = true; break;
        }
        if (!done) { missed++; printf("no room: %s %lu\n", p.to.name.c_str(), (unsigned long)p.from.size); }
    }
    FILE *f = opened(argv[1], "wb"); if (fwrite(draft.data(), 1, draft.size(), f) != draft.size() || fclose(f)) die(string("can't write ") + argv[1]);
    printf("%zu asm fns put in, %d not\n", puts.size() - missed, missed); return missed != 0;
}
