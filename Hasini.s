"""
CLI-based Library Management System
Demonstrates: Classes, Inheritance, Encapsulation
"""

from datetime import datetime, timedelta


class Item:
    def __init__(self, item_id, title, author):
        self.__item_id = item_id
        self.__title = title
        self.__author = author
        self._is_available = True

    def get_id(self):       return self.__item_id
    def get_title(self):    return self.__title
    def get_author(self):   return self.__author
    def is_available(self): return self._is_available

    def __str__(self):
        status = "Available" if self._is_available else "Checked Out"
        return f"[{self.__item_id}] '{self.__title}' by {self.__author} — {status}"


class Book(Item):
    def __init__(self, item_id, title, author, genre):
        super().__init__(item_id, title, author)
        self.__genre = genre

    def __str__(self):
        return super().__str__() + f" | Genre: {self.__genre}"


class Magazine(Item):
    def __init__(self, item_id, title, author, issue):
        super().__init__(item_id, title, author)
        self.__issue = issue

    def __str__(self):
        return super().__str__() + f" | Issue: {self.__issue}"


class Member:
    def __init__(self, member_id, name):
        self.__member_id = member_id
        self.__name = name
        self.__borrowed = {}

    def get_id(self):   return self.__member_id
    def get_name(self): return self.__name

    def borrow(self, item):
        if not item.is_available():
            print(f"  ✗ '{item.get_title()}' is not available.")
            return
        item._is_available = False
        due = datetime.now() + timedelta(days=14)
        self.__borrowed[item.get_id()] = due
        print(f"  ✓ '{item.get_title()}' borrowed by {self.__name}. Due: {due.strftime('%Y-%m-%d')}")

    def return_item(self, item):
        if item.get_id() not in self.__borrowed:
            print(f"  ✗ {self.__name} did not borrow '{item.get_title()}'.")
            return
        item._is_available = True
        due = self.__borrowed.pop(item.get_id())
        if datetime.now() > due:
            fine = (datetime.now() - due).days * 5
            print(f"  ✓ Returned. ⚠ Overdue! Fine: ₹{fine}")
        else:
            print(f"  ✓ '{item.get_title()}' returned on time.")

    def show_borrowed(self):
        if not self.__borrowed:
            print(f"  {self.__name} has no borrowed items.")
        else:
            print(f"  {self.__name}'s borrowed items:")
            for iid, due in self.__borrowed.items():
                print(f"    • ID {iid} — Due: {due.strftime('%Y-%m-%d')}")


class Library:
    def __init__(self, name):
        self.__name = name
        self.__catalog = {}
        self.__members = {}

    def add_item(self, item):
        self.__catalog[item.get_id()] = item

    def register_member(self, member):
        self.__members[member.get_id()] = member

    def find_item(self, item_id):   return self.__catalog.get(item_id)
    def find_member(self, mid):     return self.__members.get(mid)

    def show_catalog(self):
        print(f"\n{'─'*50}")
        print(f"  {self.__name} — {len(self.__catalog)} items")
        print(f"{'─'*50}")
        for item in self.__catalog.values():
            print(f"  {item}")
        print(f"{'─'*50}\n")

    def search(self, keyword):
        kw = keyword.lower()
        results = [i for i in self.__catalog.values()
                   if kw in i.get_title().lower() or kw in i.get_author().lower()]
        if results:
            for r in results: print(f"  {r}")
        else:
            print(f"  No results for '{keyword}'.")


def main():
    lib = Library("City Central Library")

    lib.add_item(Book("B001", "Clean Code", "Robert C. Martin", "Programming"))
    lib.add_item(Book("B002", "Atomic Habits", "James Clear", "Self-Help"))
    lib.add_item(Book("B003", "The Pragmatic Programmer", "Andrew Hunt", "Programming"))
    lib.add_item(Magazine("M001", "Python Weekly", "Various", "Issue #42"))

    lib.register_member(Member("M1", "Alice"))
    lib.register_member(Member("M2", "Bob"))

    menu = """
╔══════════════════════════════════╗
║    LIBRARY MANAGEMENT SYSTEM     ║
╠══════════════════════════════════╣
║  1. View Catalog                 ║
║  2. Search Item                  ║
║  3. Borrow Item                  ║
║  4. Return Item                  ║
║  5. View My Borrowed Items       ║
║  6. Exit                         ║
╚══════════════════════════════════╝"""

    while True:
        print(menu)
        choice = input("Enter choice (1-6): ").strip()

        if choice == "1":
            lib.show_catalog()

        elif choice == "2":
            kw = input("  Enter keyword: ").strip()
            lib.search(kw)

        elif choice == "3":
            mid  = input("  Member ID (M1/M2): ").strip()
            iid  = input("  Item ID to borrow: ").strip()
            m, i = lib.find_member(mid), lib.find_item(iid)
            if not m: print("  ✗ Member not found.")
            elif not i: print("  ✗ Item not found.")
            else: m.borrow(i)

        elif choice == "4":
            mid  = input("  Member ID: ").strip()
            iid  = input("  Item ID to return: ").strip()
            m, i = lib.find_member(mid), lib.find_item(iid)
            if not m: print("  ✗ Member not found.")
            elif not i: print("  ✗ Item not found.")
            else: m.return_item(i)

        elif choice == "5":
            mid = input("  Member ID: ").strip()
            m = lib.find_member(mid)
            if not m: print("  ✗ Member not found.")
            else: m.show_borrowed()

        elif choice == "6":
            print("\n  Goodbye! 📚\n")
            break

        else:
            print("  ✗ Invalid choice.")


if __name__ == "__main__":
    main()
